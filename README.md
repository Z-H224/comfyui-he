# comfyui-he 深度复刻镜像

路线：Wan2.2 VACE-Fun A14B FP8（高/低噪声双专家）+ UMT5-XXL FP8 + Wan 2.1 VAE。
深度视频作 control_video，禾基准脸作 reference_image，生成时锁脸；不熔脸。
原则：只换五官脸型，其余不变（发型/服装/动作/构图/镜头/场景/光影原样）。

## 模型（构建时烘进镜像，运行时零下载）
| 文件 | 大小 | 来源 |
|---|---|---|
| wan2.2_fun_vace_high_noise_14B_fp8_scaled.safetensors | 17.35GB | Comfy-Org/Wan_2.2_ComfyUI_Repackaged |
| wan2.2_fun_vace_low_noise_14B_fp8_scaled.safetensors | 17.35GB | 同上 |
| umt5_xxl_fp8_e4m3fn_scaled.safetensors | 6.74GB | 同上 |
| wan_2.1_vae.safetensors | 0.25GB | 同上 |
合计 41.68GB；镜像预估 50GB 上下（基础镜像+模型）。
自定义节点：ComfyUI-VideoHelperSuite（读深度视频/输出 mp4）。WanVaceToVideo 为 ComfyUI 内置节点。

## 构建（GitHub Actions）
1. 把本目录推到 GitHub 仓库（任意名）。
2. Actions 页手动运行 build-comfyui-he，或 push 到 main 自动构建。
3. 镜像推到 ghcr.io/<你的用户名>/comfyui-he:latest。
4. 首次构建后到 Packages 里把该包设为 Public（或给 Salad 配私有仓库凭据）。

## SaladCloud 部署
- 镜像：ghcr.io/<你的用户名>/comfyui-he:latest
- GPU：RTX 5090 32GB，1 副本，high priority；4 vCPU / 30GB RAM / 100GB 存储
- Gateway 端口 3000，探针 /health、/ready，鉴权开启
- 显存估算：FP8 单专家约 17.4GB 权重 + 文本编码器 6.7GB（可卸载）+ 720x960x179 帧激活/latent，峰值约 26-30GB，32GB 可跑；179 帧超训练长度 81，若 OOM 或时序漂移，改分段 81+81+重叠拼接。

## 提交任务
POST https://<gateway>/prompt ，body 为 workflows/he_depth_vace_api.json，
替换 REPLACE_WITH_HE_REFERENCE_FACE（禾基准脸裁切图，base64 data URI 或已上传文件名）
与 REPLACE_WITH_DEPTH_VIDEO（depth_motion.mp4）。请求头带 Salad-Api-Key。

## RTX 4090 24GB 版（tag: 4090）
- 镜像：ghcr.io/z-h224/comfyui-he:4090，由 .github/workflows/build-4090.yml 构建（Dockerfile.4090）。
- 量化：Wan2.2 VACE-Fun A14B GGUF Q6_K（QuantStack/Wan2.2-VACE-Fun-A14B-GGUF），高/低噪声专家各 14.52GB，采样时单专家驻留；Q8_0 为 18.66GB/专家，720x960 激活下 24GB 余量不足，故不用。UMT5-XXL FP8 6.74GB 文本编码后卸载，VAE 0.25GB。模型合计约 36GB，镜像约 44GB。
- 节点：city96/ComfyUI-GGUF（UnetLoaderGGUF）+ VideoHelperSuite；工作流 workflows/he_depth_vace_4090_api.json，VAE 用分块解码降峰值。
- 显存估算：单专家 14.5GB + 720x960x179 帧激活/latent 约 5-8GB，峰值约 20-23GB，24GB 可跑；若 179 帧 OOM，改分段 81+81+重叠拼接，不要降分辨率/步数。
- Salad 部署：RTX 4090 24GB high priority 约 $0.440/小时，4 vCPU / 38GB RAM / 100GB 存储，端口 3000。
- 身份只来自禾参考脸，深度视频只控动作空间，原视频只定服装场景色调；不熔脸。
