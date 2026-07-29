# DeepSeek Watch Mod

给 `vivo WATCH GT2` 上的第三方 DeepSeek 手表应用做的源码工程。

当前目标：

- 保留 API Key 的英文 26 键输入
- 把聊天输入改成更适合手表的小屏交互
- 保留 `Temperature / Top-P / maxTokens` 参数调整
- 通过后处理脚本把打包产物里的原生输入类型修补回去

## 目录说明

- `src/`：主源码
- `scripts/postbuild_patch.ps1`：构建后修补并重签名 RPK
- `package.json`：构建脚本入口

## 本地构建

```powershell
npm install
npm run build:patched
```

构建完成后，最终测试包会出现在：

```text
dest/com.example.deepseekkeymod.debug.0.1.0.patched.rpk
```
