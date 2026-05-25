# 2.5D 角色展示 - iOS SceneKit 重写

## 项目概述

将 Cocos Creator 2.4.13 实现的 2.5D 角色展示小游戏，使用 iOS SceneKit + UIKit 重写为原生 iOS 应用。

### 原始项目功能
- 3D 人物模型（FBX 骨骼动画）在场景中以 120°/s 持续旋转展示
- 方向光照明（强度 1.5，角度 x=-56.742°）
- 大尺寸背景图（1422x800）
- 2D UI 覆盖层：头像框、底部导航栏

### 技术栈
- **3D 渲染**: SceneKit（加载 3D 模型、光照）
- **2D UI**: UIKit（按钮、头像框、导航栏）
- **项目管理**: XcodeGen
- **语言**: Swift
- **最低支持**: iOS 15.0

## 项目结构

```
iOS_SceneKit/
├── project.yml              # XcodeGen 配置
├── README.md
├── progress.md              # 改造进度文档
├── Sources/
│   ├── App/
│   │   ├── AppDelegate.swift
│   │   └── SceneDelegate.swift
│   ├── Scenes/
│   │   └── GameViewController.swift
│   └── Views/
│       └── OverlayView.swift
├── Resources/
│   ├── Assets.xcassets/     # UI 图片资源（17 imagesets）
│   ├── Models/
│   │   ├── People.FBX      # 原始 FBX 模型
│   │   └── People.scn      # 转换后的 SceneKit 模型（仅网格，无骨骼）
│   ├── Textures/
│   │   ├── People.png      # 人物贴图
│   │   └── ui_main_tex_b_01.jpg
│   └── Info.plist
└── Tests/
    └── GameTests.swift
```

## 构建与运行

```bash
brew install xcodegen        # 如未安装
cd iOS_SceneKit
xcodegen generate
open Character25D.xcodeproj
```

## FBX 模型转换

### 当前方案（CLI，有损）

通过 assimp + ModelIO 中转，**丢失骨骼和动画**，仅保留静态网格+贴图：

```bash
brew install assimp
assimp export People.FBX People.obj
# 然后用 Swift ModelIO 脚本将 OBJ → SCN
```

### 各方案对比

| 方案 | 骨骼 | 动画 | 网格 | CLI 可用 | 备注 |
|------|:---:|:---:|:---:|:---:|------|
| assimp → OBJ → ModelIO → SCN | ❌ | ❌ | ✅ | ✅ | 当前使用 |
| assimp → DAE → SceneKit | ❌ | ❌ | ❌ | - | SceneKit 无法解析 assimp 的 DAE |
| assimp → glTF → SceneKit | ❌ | ❌ | ❌ | - | SceneKit 不支持 glTF 文件加载 |
| **Blender headless → USDZ** | ✅ | ✅ | ✅ | ✅ | **推荐，需安装 Blender (~400MB)** |
| Apple usdzconvert | ✅ | ✅ | ✅ | ✅ | 需从 developer.apple.com 下载 USD Python Tools |
| Xcode SceneKit Editor | - | - | - | ❌ | Xcode 26 已移除 FBX 转换功能 |
| realitytool (Xcode 自带) | ❌ | ❌ | ❌ | - | 仅支持编译已有 USD 资源 |

### 推荐方案：Blender CLI

```bash
brew install --cask blender

blender --background --python-expr "
import bpy
bpy.ops.import_scene.fbx(filepath='Resources/Models/People.FBX')
bpy.ops.wm.usd_export(filepath='Resources/Models/People.usdz', export_animation=True)
"
```

导出的 `.usdz` 可被 SceneKit 直接加载，完整保留骨骼和动画。

### 已知限制

- Xcode 26 (17C52) 已移除 SceneKit Editor 中的 "Convert to SceneKit scene file" 菜单
- `usd-core` Python 包不支持读取 glTF/glb 格式
- `xcrun scntool` 命令行不包含 FBX SDK，无法解析 FBX 文件

## 改造进度

| 阶段 | 内容 | 状态 |
|------|------|------|
| Phase 1 | 项目骨架搭建 | ✅ |
| Phase 2 | 3D 场景基础（相机、光照、背景） | ✅ |
| Phase 3 | 3D 模型加载与旋转动画 | ✅（静态网格） |
| Phase 4 | 2D UI 覆盖层 | ✅ |
| Phase 5 | 骨骼动画（需 Blender 转 USDZ） | ⬜ |

## 关键参数对照

| 参数 | Cocos 值 | SceneKit 对应 |
|------|---------|--------------|
| 相机 FOV | 60° | SCNCamera.fieldOfView = 60 |
| 近/远裁面 | 0.1 / 4096 | zNear = 0.1, zFar = 4096 |
| 光照强度 | 1.5 | SCNLight.intensity = 1500 |
| 光照角度 | x=-56.742° | eulerAngles.x = -0.99 rad |
| 人物初始旋转 | Y=120° | eulerAngles.y = 2.094 rad |
| 旋转速度 | 120°/s | SCNAction.rotateBy(y: 2π, duration: 3) |
| 模型实际尺寸 | — | 宽88 × 高85 × 深16 单位 |
| 相机位置 | — | SCNVector3(0, 40, 120) |

---

## iOS 3D 游戏开发流程（SceneKit）

### 技术选型

| 框架 | 适用场景 | 特点 |
|------|---------|------|
| **SceneKit** | 3D 游戏、角色展示、可视化 | 成熟稳定，支持物理引擎、粒子、骨骼动画，与 UIKit/SpriteKit 混合使用 |
| RealityKit | AR 应用、空间计算 | 面向 AR/VisionOS，PBR 渲染，不适合传统游戏 |
| Metal | 高性能自定义渲染 | 底层 GPU API，需自行实现渲染管线 |
| Unity/Unreal | 大型跨平台游戏 | 第三方引擎，功能全面但包体大 |

### 典型开发流程

```
1. 建模阶段（美术）
   Blender / Maya / 3ds Max → 导出 FBX/glTF

2. 资源转换（开发）
   FBX → Blender CLI → USDZ/DAE
   或 FBX → Xcode SceneKit Editor → .scn（Xcode 26 已移除）

3. 场景搭建
   代码构建 SCNScene / 或 Xcode Scene Editor (.scn 文件)

4. 逻辑开发
   SCNAction（动画）/ SCNPhysicsBody（物理）/ SCNRenderer（自定义渲染）

5. UI 叠加
   SCNView + UIKit overlay / SpriteKit overlay (SCNView.overlaySKScene)

6. 优化发布
   LOD、纹理压缩、遮挡剔除、Metal shader 优化
```

### 3D 素材格式一览

#### SceneKit 原生支持的格式

| 格式 | 扩展名 | 骨骼 | 动画 | 说明 |
|------|--------|:---:|:---:|------|
| **SceneKit Archive** | `.scn` | ✅ | ✅ | SceneKit 原生格式，加载最快 |
| **USDZ** | `.usdz` | ✅ | ✅ | Apple 推荐格式，支持 AR Quick Look |
| **USD** | `.usd/.usda/.usdc` | ✅ | ✅ | 通用场景描述，USDZ 的基础 |
| **COLLADA** | `.dae` | ✅ | ✅ | XML 格式，需符合 Apple 规范 |
| **Alembic** | `.abc` | ❌ | ✅ | 顶点动画/流体缓存 |
| **OBJ** | `.obj` | ❌ | ❌ | 仅静态网格 + UV |
| **STL** | `.stl` | ❌ | ❌ | 3D 打印格式，无材质 |
| **PLY** | `.ply` | ❌ | ❌ | 点云/扫描数据 |

#### 常见源文件格式（需转换）

| 格式 | 扩展名 | 来源 | 转换方式 |
|------|--------|------|---------|
| **FBX** | `.fbx` | Maya/3ds Max/Blender | Blender CLI → USDZ |
| **glTF/GLB** | `.gltf/.glb` | Blender/Web3D | Blender CLI → USDZ |
| **Blend** | `.blend` | Blender | Blender CLI → USDZ |
| **MAX** | `.max` | 3ds Max | 需先在 3ds Max 中导出 FBX |
| **C4D** | `.c4d` | Cinema 4D | 导出 FBX 或 USD |

#### 纹理/贴图格式

| 格式 | 用途 | 说明 |
|------|------|------|
| `.png` | 通用贴图（含透明通道） | 最常用 |
| `.jpg` | 大尺寸背景/无透明 | 文件小 |
| `.exr/.hdr` | 环境光照贴图 (IBL) | 高动态范围 |
| `.ktx/.astc` | GPU 压缩纹理 | 运行时性能最优 |

### 推荐工作流

```
美术交付 FBX + 贴图 PNG
        ↓
Blender CLI (headless)
        ↓
    People.usdz（含骨骼、动画、材质）
        ↓
Xcode 项目 Resources/
        ↓
SCNScene(url:) 加载 → SCNView 渲染
```

**关键命令：**
```bash
# 安装 Blender
brew install --cask blender

# FBX → USDZ（保留骨骼+动画+材质）
blender --background --python-expr "
import bpy
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath='input.fbx')
bpy.ops.wm.usd_export(filepath='output.usdz', export_animation=True, export_materials=True)
"

# USDZ → SCN（可选，用 Swift 脚本）
# SceneKit 可直接加载 .usdz，无需转 .scn
```
