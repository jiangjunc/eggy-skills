-- 官方基础物件的几何数据，用于脚本化场景搭建。
-- 表键是摆放记录引用基础几何数据时使用的键。
-- 表键格式为 official.preset.<presetId>，与 assetId 的数字部分对应。
-- 每条记录保存 assetId、meshId、nativeSize 和 features。
-- 文件中的 assetId、meshId、nativeSize 和已记录的 features 视为已校准，不重复测量。
-- 只在缺失且本次要用的 feature、版本/外观不一致或解析失败时补测。
--
-- features 是组件特性集合，不固定格式，按实际需要记录。
-- 所有 feature 数值均为 Scale = 1 时的局部值，不带缩放。
-- 点偏移特性：键名以 PointOffset 结尾，值为相对组件放置基准的局部坐标偏移；
-- 方向特性：键名以 Direction 结尾，值为局部坐标单位方向 {x, y, z}；
-- 数值特性：半径、宽度、深度、圆弧角度、数量等直接记录；
-- 布尔特性：hollow、sideConcave、collisionOnly 等按实际事实记录。
-- 通用点偏移特性按 nativeSize 和放置基准换算：
-- bottomCenterPointOffset、centerPointOffset、topCenterPointOffset。
-- 带 X/Z 偏移的预设按实际中心写入；没有明确几何依据的特殊 feature 不写入。
-- 构建脚本选择不存在的 feature 时必须失败，不能退回中心或使用估算值。
-- 官方记录不需要再校准；只有缺少本次所需 feature 或版本/外观变化时才补测。
-- 人类可读名称和放置基准说明在 geometry-calibration.md 附录，不写在该文件。
-- prefabId 和 UnitID 不写入：prefabId 只在当前地图有效，UnitID 只在当前会话有效。
-- 在项目中使用时，把文件复制到项目的 data/ 目录，
-- 与 CustomAsset.lua、OfficialAsset.lua 同级。

return {
    -- 编辑器预设
    ["official.preset.106301"] = {
        assetId = "official://preset/106301",
        meshId = "official://mesh/59268",
        nativeSize = {1, 1, 1},
        features = {
            bottomCenterPointOffset = {0, 0, 0},
            centerPointOffset = {0, 0.5, 0},
            topCenterPointOffset = {0, 1, 0},
        },
    },
    ["official.preset.105206"] = { assetId = "official://preset/105206", meshId = "official://mesh/59269", nativeSize = {3, 1, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 0.5, 0}, topCenterPointOffset = {0, 1, 0}, axisDirection = {0, 1, 0}, outerRadius = 1.5, innerRadius = 1.2, hollow = true } },
    ["official.preset.105207"] = { assetId = "official://preset/105207", meshId = "official://mesh/59270", nativeSize = {3, 3, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, axisDirection = {0, 1, 0}, baseRadius = 1.5, topRadius = 1.125 } },
    ["official.preset.105208"] = { assetId = "official://preset/105208", meshId = "official://mesh/59271", nativeSize = {3, 3, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, axisDirection = {0, 1, 0}, baseRadius = 1.5, tipDirection = {0, 1, 0} } },
    ["official.preset.105209"] = { assetId = "official://preset/105209", meshId = "official://mesh/59272", nativeSize = {3, 3, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, axisDirection = {0, 1, 0}, radius = 3, arcAngleDegrees = 90, circleCenterPointOffset = {1.5, 0, 1.5} } },
    ["official.preset.105225"] = { assetId = "official://preset/105225", meshId = "official://mesh/59289", nativeSize = {9, 2, 9}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1, 0}, topCenterPointOffset = {0, 2, 0}, axisDirection = {0, 1, 0}, outerRadius = 9, innerRadius = 7, arcAngleDegrees = 90, circleCenterPointOffset = {-4.5, 0, 4.5}, hollow = true } },
    ["official.preset.105210"] = { assetId = "official://preset/105210", meshId = "official://mesh/59273", nativeSize = {3, 3, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, axisDirection = {0, 1, 0}, radius = 1.5 } },
    ["official.preset.105211"] = { assetId = "official://preset/105211", meshId = "official://mesh/59274", nativeSize = {3, 3, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, radius = 1.5 } },
    ["official.preset.105212"] = { assetId = "official://preset/105212", meshId = "official://mesh/59275", nativeSize = {3, 1.5, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 0.75, 0}, topCenterPointOffset = {0, 1.5, 0}, axisDirection = {0, 1, 0}, radius = 1.5, flatFaceDirection = {0, -1, 0} } },
    ["official.preset.105220"] = { assetId = "official://preset/105220", meshId = "official://mesh/59284", nativeSize = {3, 1.5, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 0.75, 0}, topCenterPointOffset = {0, 1.5, 0}, axisDirection = {0, 1, 0}, outerRadius = 1.5, openingDirection = {0, -1, 0}, hollow = true } },
    ["official.preset.1101635"] = { assetId = "official://preset/1101635", meshId = "official://mesh/50242", nativeSize = {3, 3, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, collisionOnly = true } },
    ["official.preset.100251"] = { assetId = "official://preset/100251", meshId = "official://mesh/50355", nativeSize = {3, 3, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, collisionOnly = true, radius = 1.5 } },
    ["official.preset.100250"] = { assetId = "official://preset/100250", meshId = "official://mesh/50354", nativeSize = {3, 3, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, collisionOnly = true, axisDirection = {0, 1, 0}, radius = 1.5 } },
    ["official.preset.105215"] = { assetId = "official://preset/105215", meshId = "official://mesh/59279", nativeSize = {3, 1, 6}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 0.5, 0}, topCenterPointOffset = {0, 1, 0}, axisDirection = {0, 1, 0}, outerRadius = 3, innerRadius = 2.54, arcAngleDegrees = 180, openingDirection = {-1, 0, 0}, circleCenterPointOffset = {-1.487, 0, 0}, hollow = true } },
    ["official.preset.1504182"] = { assetId = "official://preset/1504182", meshId = "official://mesh/7000079", nativeSize = {10, 5, 1.5}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 2.5, 0}, topCenterPointOffset = {0, 5, 0}, surfaceNormalDirection = {0, 0, 1}, outerRadius = 5, innerRadius = 4, arcAngleDegrees = 180, openingDirection = {0, -1, 0}, circleCenterPointOffset = {0, 0, 0}, hollow = true } },
    ["official.preset.105226"] = { assetId = "official://preset/105226", meshId = "official://mesh/59290", nativeSize = {9, 2, 9}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1, 0}, topCenterPointOffset = {0, 2, 0}, axisDirection = {0, 1, 0}, outerRadius = 9, innerRadius = 7, arcAngleDegrees = 90, circleCenterPointOffset = {-4.5, 0, 4.5}, hollow = true } },
    ["official.preset.105216"] = { assetId = "official://preset/105216", meshId = "official://mesh/59280", nativeSize = {3, 3, 1.5}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, axisDirection = {0, 1, 0}, radius = 1.5, arcAngleDegrees = 180, flatFaceDirection = {0, 0, 1}, arcFaceDirection = {0, 0, -1}, circleCenterPointOffset = {0, 0, 0.75} } },
    ["official.preset.105228"] = { assetId = "official://preset/105228", meshId = "official://mesh/59292", nativeSize = {3, 3, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, axisDirection = {0, 1, 0}, baseRightAnglePointOffset = {1.5, 0, -1.5} } },
    ["official.preset.105217"] = { assetId = "official://preset/105217", meshId = "official://mesh/59281", nativeSize = {3, 3, 2.6}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, axisDirection = {0, 1, 0}, tipDirection = {0, 0, -1}, baseEdgeDirection = {0, 0, 1} } },
    ["official.preset.105222"] = { assetId = "official://preset/105222", meshId = "official://mesh/59286", nativeSize = {3, 3, 2.5}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, axisDirection = {0, 1, 0}, circumradius = 1.5, acrossFlats = 2.5, vertexDirection = {1, 0, 0} } },
    ["official.preset.105230"] = { assetId = "official://preset/105230", meshId = "official://mesh/59294", nativeSize = {3, 3, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, axisDirection = {0, 1, 0}, baseWidth = 3, baseDepth = 3, topWidth = 2, topDepth = 2 } },
    ["official.preset.105221"] = { assetId = "official://preset/105221", meshId = "official://mesh/59285", nativeSize = {3, 3, 2.6}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, axisDirection = {0, 1, 0}, taperDirection = {0, 1, 0} } },
    ["official.preset.105229"] = { assetId = "official://preset/105229", meshId = "official://mesh/59293", nativeSize = {3, 3, 2.6}, features = { bottomCenterPointOffset = {-0.375, 0, 0.6495}, centerPointOffset = {-0.375, 1.5, 0.6495}, topCenterPointOffset = {-0.375, 3, 0.6495}, axisDirection = {0, 1, 0}, tipDirection = {0, 1, 0} } },
    ["official.preset.105227"] = { assetId = "official://preset/105227", meshId = "official://mesh/59291", nativeSize = {3, 3, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, axisDirection = {0, 1, 0}, baseWidth = 3, baseDepth = 3, tipDirection = {0, 1, 0} } },
    ["official.preset.105214"] = { assetId = "official://preset/105214", meshId = "official://mesh/59278", nativeSize = {1, 3, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, surfaceNormalDirection = {1, 0, 0}, tipDirection = {0, -1, 0} } },
    ["official.preset.105219"] = { assetId = "official://preset/105219", meshId = "official://mesh/59283", nativeSize = {3, 2, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1, 0}, topCenterPointOffset = {0, 2, 0}, axisDirection = {0, 1, 0}, baseRadius = 1.5, topRadius = 0.918, sideConcave = true } },
    ["official.preset.105224"] = { assetId = "official://preset/105224", meshId = "official://mesh/59288", nativeSize = {2, 3, 2}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, axisDirection = {0, 1, 0}, maxRadius = 1 } },
    ["official.preset.105232"] = { assetId = "official://preset/105232", meshId = "official://mesh/59296", nativeSize = {1, 3, 3.2}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, surfaceNormalDirection = {1, 0, 0}, tipDirection = {0, 1, 0}, tipCount = 5 } },
    ["official.preset.105238"] = { assetId = "official://preset/105238", meshId = "official://mesh/59302", nativeSize = {3, 2.5, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.25, 0}, topCenterPointOffset = {0, 2.5, 0}, axisDirection = {0, 1, 0}, tipDirection = {0, -1, 0} } },
    ["official.preset.105236"] = { assetId = "official://preset/105236", meshId = "official://mesh/59300", nativeSize = {3, 1.5, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 0.75, 0}, topCenterPointOffset = {0, 1.5, 0}, apexPointOffset = {0, 1.5, -1.5} } },
    ["official.preset.105234"] = { assetId = "official://preset/105234", meshId = "official://mesh/59298", nativeSize = {3, 3, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.5, 0}, topCenterPointOffset = {0, 3, 0}, axisDirection = {0, 1, 0}, outerBaseRadius = 1.5, outerTopRadius = 1.129, innerBaseRadius = 1.301, innerTopRadius = 0.93, hollow = true } },
    ["official.preset.105218"] = { assetId = "official://preset/105218", meshId = "official://mesh/59282", nativeSize = {2, 3.5, 2}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.75, 0}, topCenterPointOffset = {0, 3.5, 0}, axisDirection = {0, 1, 0}, maxRadius = 1 } },
    ["official.preset.105213"] = { assetId = "official://preset/105213", meshId = "official://mesh/59277", nativeSize = {2, 3.5, 2}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.75, 0}, topCenterPointOffset = {0, 3.5, 0}, axisDirection = {0, 1, 0}, maxRadius = 1, sideConcave = true } },
    ["official.preset.105237"] = { assetId = "official://preset/105237", meshId = "official://mesh/59301", nativeSize = {2, 3.5, 2}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.75, 0}, topCenterPointOffset = {0, 3.5, 0}, axisDirection = {0, 1, 0}, maxRadius = 1 } },
    ["official.preset.105233"] = { assetId = "official://preset/105233", meshId = "official://mesh/59297", nativeSize = {2, 3.5, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 1.75, 0}, topCenterPointOffset = {0, 3.5, 0}, axisDirection = {0, 1, 0}, maxRadius = 1, bendDirection = {0, 0, 1} } },
    ["official.preset.105231"] = { assetId = "official://preset/105231", meshId = "official://mesh/59295", nativeSize = {1.5, 6, 3}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 3, 0}, topCenterPointOffset = {0, 6, 0}, surfaceNormalDirection = {1, 0, 0} } },
    ["official.preset.105223"] = { assetId = "official://preset/105223", meshId = "official://mesh/59287", nativeSize = {3, 6, 3.5}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 3, 0}, topCenterPointOffset = {0, 6, 0}, surfaceNormalDirection = {1, 0, 0} } },
    ["official.preset.105235"] = { assetId = "official://preset/105235", meshId = "official://mesh/59299", nativeSize = {1.5, 6, 2}, features = { bottomCenterPointOffset = {0, 0, 0}, centerPointOffset = {0, 3, 0}, topCenterPointOffset = {0, 6, 0}, surfaceNormalDirection = {1, 0, 0} } },
}
