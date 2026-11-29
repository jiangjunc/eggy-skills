/**
 * orbit-camera.js
 * Neox 预览轨道相机控制模块 + 帧渲染
 *
 * 用法：
 *   const orbit = new OrbitCamera(canvasEl, backend, 'plugin_id', debugLog);
 *   orbit.init();                          // 初始化事件监听
 *   await orbit.initScene();               // 初始化预览场景（返回 controller_id）
 *   orbit.startStream(512, 512);           // 启动帧流
 *   // 切换预览时可重置：orbit.reset();
 *   // 销毁时：orbit.destroy();
 */

/* global OrbitCamera — 不使用 ES Module，兼容 file:// 协议下的 QWebEngineView */
window.OrbitCamera = class OrbitCamera {
	/**
	 * @param {HTMLCanvasElement} canvas      渲染目标 canvas 元素（同时绑定交互事件）
	 * @param {object}            backend     QWebChannel 暴露的 Python 后端对象
	 * @param {string}            pluginId    插件唯一标识符，用于绑定 backendSignal
	 * @param {function}          log         日志函数（可选）
	 * @param {string}            subId       子 ID（可选，同一插件多个预览区域）
	 */
	constructor(canvas, backend, pluginId, log, subId) {
		this._canvas      = canvas;
		this._container   = canvas;          // 交互事件绑定到 canvas
		this._ctx         = canvas.getContext('2d');
		this._backend     = backend;
		this._pluginId    = pluginId;
		this._subId       = subId || 'default';
		this._log         = log || console.log;

		// controller_id（由 initScene 获取）
		this._controllerId = null;

		// 帧渲染状态
		this._streamStarted = false;
		this._frameCount    = 0;
		this._lastFrameTime = 0;
		this._fps           = 0;

		// 相机轨道状态（球面坐标）
		this._cameraState = {
			azimuth   : 0,       // 方位角（弧度），0 = 正前方，正值向右
			elevation : 0.3,     // 仰角（弧度），正值向上，初始约17°,俯视
			distance  : 15,      // 相机到目标点的距离
			targetX   : 0,       // 目标点 X（相机看向的位置）
			targetY   : 0,       // 目标点 Y
			targetZ   : 0,       // 目标点 Z
		};

		// 鼠标拖拽状态
		this._isDragging  = false;
		this._lastMouseX  = 0;
		this._lastMouseY  = 0;
		this._sensitivity = 0.005; // 像素 -> 弧度换算系数

		// RAF 节流标志
		this._rafPending  = false;

		// 键盘步长（5° -> 弧度）
		this._keyStep = 5 * Math.PI / 180;

		// 相机 pitch 限制（弧度）
		this._pitchMin = -80 * Math.PI / 180;
		this._pitchMax =  80 * Math.PI / 180;

		// distance 限制
		this._distMin = 1.0;
		this._distMax = 200.0;

		// 事件处理器引用（用于 removeEventListener）
		this._onMouseDown      = this._handleMouseDown.bind(this);
		this._onMouseMove      = this._handleMouseMove.bind(this);
		this._onMouseUp        = this._handleMouseUp.bind(this);
		this._onWheel          = this._handleWheel.bind(this);
		this._onKeyDown        = this._handleKeyDown.bind(this);
		this._onBackendSignal  = this._handleBackendSignal.bind(this);
	}

	// ----------------------------------------------------------------
	// 公开 API
	// ----------------------------------------------------------------

	/** 初始化并绑定所有事件监听器 */
	init() {
		const el = this._container;
		el.addEventListener('mousedown', this._onMouseDown);
		el.addEventListener('mousemove', this._onMouseMove);
		el.addEventListener('mouseup',   this._onMouseUp);
		el.addEventListener('mouseleave',this._onMouseUp);   // 拖出容器也停止
		el.addEventListener('wheel',     this._onWheel, { passive: false });
		el.addEventListener('keydown',   this._onKeyDown);
		// 禁用右键菜单
		el.addEventListener('contextmenu', function(e) { e.preventDefault(); });
		
		// 连接后端通用信号（用于接收 frameReady 等推送）
		if (this._backend && this._backend.backendSignal) {
			this._backend.backendSignal.connect(this._onBackendSignal);
			this._log('[OrbitCamera] backendSignal 信号已连接');
		} else {
			this._log('[OrbitCamera] 警告: backend.backendSignal 不存在');
		}
	}

	/** 销毁，移除所有事件监听器 */
	destroy() {
		const el = this._container;
		el.removeEventListener('mousedown', this._onMouseDown);
		el.removeEventListener('mousemove', this._onMouseMove);
		el.removeEventListener('mouseup',   this._onMouseUp);
		el.removeEventListener('mouseleave',this._onMouseUp);
		el.removeEventListener('wheel',     this._onWheel);
		el.removeEventListener('keydown',   this._onKeyDown);
		
		// 停止帧流
		this.stopStream();
		
		// 断开后端信号
		if (this._backend && this._backend.backendSignal) {
			try {
				this._backend.backendSignal.disconnect(this._onBackendSignal);
			} catch (e) {
				// 忽略断开错误
			}
		}
	}

	/** 重置相机到默认状态 */
	reset() {
		this._cameraState.azimuth   = 0;
		this._cameraState.elevation = 0.3;  // 约17°俯视
		this._cameraState.distance  = 15;
		this._cameraState.targetX   = 0;
		this._cameraState.targetY   = 0;
		this._cameraState.targetZ   = 0;
		this._scheduleCameraUpdate();
	}

	/** 更新目标点位置（加载新模型/特效后调用） */
	setTarget(x, y, z) {
		this._cameraState.targetX = x || 0;
		this._cameraState.targetY = y || 0;
		this._cameraState.targetZ = z || 0;
		this._scheduleCameraUpdate();
	}

	/**
	 * 初始化预览场景（必须在 startStream 之前调用）
	 * @returns {Promise<string>} controller_id
	 */
	async initScene() {
		if (this._controllerId) {
			this._log('[OrbitCamera] 场景已初始化: ' + this._controllerId);
			return this._controllerId;
		}

		if (!this._backend || !this._backend.runEditorAPI) {
			this._log('[OrbitCamera] backend.runEditorAPI 不存在');
			return null;
		}

		this._log('[OrbitCamera] init_preview_scene: plugin_id=' + this._pluginId + ', subId=' + this._subId);

		const result = await new Promise((resolve) => {
			this._backend.runEditorAPI('init_preview_scene', [this._pluginId, this._subId], (res) => {
				resolve(res);
			});
		});

		if (result && result.success) {
			this._controllerId = result.result;
			this._log('[OrbitCamera] controller_id: ' + this._controllerId);
			return this._controllerId;
		} else {
			this._log('[OrbitCamera] init failed: ' + (result ? result.error : 'unknown'));
			return null;
		}
	}

	/** 获取 controller_id */
	getControllerId() {
		return this._controllerId;
	}

	/**
	 * 启动预览帧流
	 * @param {number} width  渲染宽度
	 * @param {number} height 渲染高度
	 */
	startStream(width, height) {
		if (this._streamStarted) {
			this._log('[OrbitCamera] 帧流已在运行中');
			return;
		}

		if (!this._controllerId) {
			this._log('[OrbitCamera] 错误: 请先调用 initScene()');
			return;
		}
		
		width  = width  || this._canvas.width  || 512;
		height = height || this._canvas.height || 512;
		
		// 设置 canvas 尺寸
		this._canvas.width  = width;
		this._canvas.height = height;
		
		this._log('[OrbitCamera] 启动帧流 ' + width + 'x' + height);
		
		// 通过 EditorAPI 启动帧流
		if (this._backend && this._backend.runEditorAPI) {
			this._backend.runEditorAPI('start_preview_stream', [this._controllerId, width, height]);
			this._streamStarted = true;
			this._frameCount    = 0;
			this._lastFrameTime = performance.now();
		} else {
			this._log('[OrbitCamera] 错误: backend.runEditorAPI 不存在');
		}
	}

	/** 停止预览帧流 */
	stopStream() {
		if (!this._streamStarted) return;
		
		this._log('[OrbitCamera] 停止帧流');
		
		// 通过 EditorAPI 停止帧流
		if (this._backend && this._backend.runEditorAPI && this._controllerId) {
			this._backend.runEditorAPI('stop_preview_stream', [this._controllerId]);
		}
		this._streamStarted = false;
	}

	/** 获取当前帧率 */
	getFPS() {
		return this._fps;
	}

	// ----------------------------------------------------------------
	// 私有：帧渲染
	// ----------------------------------------------------------------

	/**
	 * 处理通用后端信号
	 * @param {object} payload  格式: { method: 'frameReady', plugin_id: str, sub_id: str, data: '...' }
	 */
	_handleBackendSignal(payload) {
		if (!payload || typeof payload !== 'object') return;

		// 根据 plugin_id 和 sub_id 过滤，只处理属于自己的消息
		if (payload.plugin_id !== this._pluginId || payload.sub_id !== this._subId) {
			return;
		}
		
		switch (payload.method) {
			case 'frameReady':
				this._handleFrameReady(payload.data);
				break;
			// 未来可扩展其他方法
			default:
				// 忽略未知方法
				break;
		}
	}

	_handleFrameReady(base64Data) {
		if (!base64Data) return;
		
		const recvTime = performance.now();
		this._frameCount++;
		
		// 统计推送帧率（收到帧的频率）
		if (!this._recvFrameCount) this._recvFrameCount = 0;
		if (!this._lastRecvStatsTime) this._lastRecvStatsTime = recvTime;
		this._recvFrameCount++;
		
		// 计算 FPS（每秒更新一次）
		const elapsed = recvTime - this._lastFrameTime;
		if (elapsed >= 1000) {
			this._fps = Math.round(this._frameCount * 1000 / elapsed);
			this._frameCount = 0;
			this._lastFrameTime = recvTime;
		}
		
		// 计算推送帧率统计（每秒更新一次）
		const recvElapsed = recvTime - this._lastRecvStatsTime;
		if (recvElapsed >= 1000) {
			this._recvFps = Math.round(this._recvFrameCount * 1000 / recvElapsed);
			this._recvFrameCount = 0;
			this._lastRecvStatsTime = recvTime;
		}
		
		// 绘制帧到 Canvas
		const img = new Image();
		const drawStartTime = recvTime;
		img.onload = () => {
			const decodeTime = performance.now();
			this._ctx.clearRect(0, 0, this._canvas.width, this._canvas.height);
			this._ctx.drawImage(img, 0, 0);
			const drawEndTime = performance.now();
			
			// 统计显示帧率
			if (!this._displayFrameCount) this._displayFrameCount = 0;
			if (!this._lastDisplayStatsTime) this._lastDisplayStatsTime = drawEndTime;
			this._displayFrameCount++;
			
			const displayElapsed = drawEndTime - this._lastDisplayStatsTime;
			if (displayElapsed >= 1000) {
				this._displayFps = Math.round(this._displayFrameCount * 1000 / displayElapsed);
				this._displayFrameCount = 0;
				this._lastDisplayStatsTime = drawEndTime;
				
				// 每秒输出一次详细性能日志
				const decodeMs = (decodeTime - drawStartTime).toFixed(1);
				const drawMs = (drawEndTime - decodeTime).toFixed(1);
				const dataSize = Math.round(base64Data.length / 1024);
				this._log('[Perf] recv=' + (this._recvFps || '--') + 'fps, display=' + this._displayFps + 'fps, decode=' + decodeMs + 'ms, draw=' + drawMs + 'ms, size=' + dataSize + 'KB');
			}
		};
		img.onerror = (e) => {
			this._log('[OrbitCamera] 帧图像加载失败');
		};
		img.src = base64Data;  // 预期格式: "data:image/png;base64,..."
	}

	// ----------------------------------------------------------------
	// 私有：事件处理器
	// ----------------------------------------------------------------

	_handleMouseDown(e) {
		// 点击 input / button 等交互元素时，不拦截，让其正常获焦
		var tag = e.target && e.target.tagName;
		if (tag === 'INPUT' || tag === 'BUTTON' || tag === 'SELECT' || tag === 'TEXTAREA') return;
		
		if (e.button === 0) {
			// 左键：移动模式
			this._isMoving = true;
			this._isRotating = false;
		} else if (e.button === 2) {
			// 右键：旋转模式
			this._isMoving = false;
			this._isRotating = true;
		} else {
			return;
		}
		
		this._lastMouseX = e.clientX;
		this._lastMouseY = e.clientY;
		this._container.focus();
		e.preventDefault();
	}

	_handleMouseMove(e) {
		if (!this._isMoving && !this._isRotating) return;
		
		const dx = e.clientX - this._lastMouseX;
		const dy = e.clientY - this._lastMouseY;
		this._lastMouseX = e.clientX;
		this._lastMouseY = e.clientY;

		if (this._isRotating) {
			// 右键：相机围绕目标点旋转（轨道相机）
			// 鼠标往右拖 → azimuth 增加 → 相机向右绕
			this._cameraState.azimuth   += dx * this._sensitivity;
			// 鼠标往上拖 → elevation 增加 → 相机向上抬
			this._cameraState.elevation += dy * this._sensitivity;
			// 限制仰角范围
			this._cameraState.elevation = Math.max(this._pitchMin, Math.min(this._pitchMax, this._cameraState.elevation));
			this._scheduleCameraUpdate();
		} else if (this._isMoving) {
			// 左键：平移目标点（相机跟随）
			// 根据当前相机方位角计算平移方向
			const azim = this._cameraState.azimuth;
			const moveScale = 0.01 * this._cameraState.distance;
			// 在水平面上平移
			this._cameraState.targetX -= dx * moveScale * Math.cos(azim);
			this._cameraState.targetZ -= dx * moveScale * Math.sin(azim);
			this._cameraState.targetY += dy * moveScale;
			this._scheduleCameraUpdate();
		}
	}

	_handleMouseUp(e) {
		this._isMoving = false;
		this._isRotating = false;
	}

	_handleWheel(e) {
		e.preventDefault();
		const delta = e.deltaY > 0 ? 1.2 : (1 / 1.2);
		this._cameraState.distance = Math.max(this._distMin, Math.min(this._distMax, this._cameraState.distance * delta));
		this._scheduleCameraUpdate();
	}

	_handleKeyDown(e) {
		// 键盘事件可能被 Qt 吞掉，保留但不依赖
	}

	// ----------------------------------------------------------------
	// 私有：RAF 节流 + API 发送
	// ----------------------------------------------------------------

	/** 调度一次相机轨道更新（节流：最多每 50ms 更新一次） */
	_scheduleCameraUpdate() {
		if (this._cameraUpdatePending) return;
		this._cameraUpdatePending = true;
		
		const now = performance.now();
		const elapsed = now - (this._lastCameraUpdateTime || 0);
		const minInterval = 50;  // 最小更新间隔 50ms（约 20fps）
		
		if (elapsed >= minInterval) {
			// 立即更新
			this._sendCameraUpdate();
			this._lastCameraUpdateTime = now;
			this._cameraUpdatePending = false;
		} else {
			// 延迟到下一个间隔
			setTimeout(() => {
				this._sendCameraUpdate();
				this._lastCameraUpdateTime = performance.now();
				this._cameraUpdatePending = false;
			}, minInterval - elapsed);
		}
	}

	/** 通过 EditorAPI 更新相机轨道位置 */
	_sendCameraUpdate() {
		if (!this._backend || !this._controllerId) return;
		const { azimuth, elevation, distance, targetX, targetY, targetZ } = this._cameraState;
		// 设置相机轨道
		this._backend.runEditorAPI('set_camera_orbit', [
			this._controllerId, azimuth, elevation, distance, targetX, targetY, targetZ
		]);
	}
}