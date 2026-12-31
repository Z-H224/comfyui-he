FROM ghcr.io/saladtechnologies/comfyui-api:comfy0.7.0-api1.16.1-torch2.8.0-cuda12.8-runtime
# Wan2.2 VACE-Fun A14B FP8 + UMT5 FP8 + Wan VAE, baked in (no runtime download)
ARG HF=https://huggingface.co/Comfy-Org/Wan_2.2_ComfyUI_Repackaged/resolve/main/split_files
RUN set -eux; \
  mkdir -p /opt/ComfyUI/models/diffusion_models /opt/ComfyUI/models/text_encoders /opt/ComfyUI/models/vae; \
  curl -fL --retry 5 -o /opt/ComfyUI/models/diffusion_models/wan2.2_fun_vace_high_noise_14B_fp8_scaled.safetensors $HF/diffusion_models/wan2.2_fun_vace_high_noise_14B_fp8_scaled.safetensors; \
  curl -fL --retry 5 -o /opt/ComfyUI/models/diffusion_models/wan2.2_fun_vace_low_noise_14B_fp8_scaled.safetensors $HF/diffusion_models/wan2.2_fun_vace_low_noise_14B_fp8_scaled.safetensors; \
  curl -fL --retry 5 -o /opt/ComfyUI/models/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors $HF/text_encoders/umt5_xxl_fp8_e4m3fn_scaled.safetensors; \
  curl -fL --retry 5 -o /opt/ComfyUI/models/vae/wan_2.1_vae.safetensors $HF/vae/wan_2.1_vae.safetensors
# Video load/combine nodes (depth video in, mp4 out)
RUN git clone --depth 1 https://github.com/Kosinkadink/ComfyUI-VideoHelperSuite /opt/ComfyUI/custom_nodes/ComfyUI-VideoHelperSuite \
 && pip install --no-cache-dir -r /opt/ComfyUI/custom_nodes/ComfyUI-VideoHelperSuite/requirements.txt || true
COPY workflows/ /workflows/
