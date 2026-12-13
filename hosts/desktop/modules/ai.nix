{ pkgs, ... }:

let
  ollamaPort = 11434;
  webuiPort = 8080;
in
{
  hardware.amdgpu.opencl.enable = true;
  services.lact.enable = true;

  zramSwap = {
    enable = true;
    memoryPercent = 25;
  };

  services.ollama = {
    enable = true;
    package = pkgs.ollama-rocm;
    host = "127.0.0.1";
    port = ollamaPort;

    environmentVariables = {
      OLLAMA_FLASH_ATTENTION = "1";
      OLLAMA_KV_CACHE_TYPE = "q8_0";
      OLLAMA_CONTEXT_LENGTH = "32768";
      OLLAMA_NUM_PARALLEL = "1";
      OLLAMA_MAX_LOADED_MODELS = "2";
      OLLAMA_KEEP_ALIVE = "15m";
    };

    loadModels = [
      "gemma4:12b-it-qat"
      "MobiusDevelopment/Gemma4-12B-Uncensored-A8F4-256K"
      "qwen3-embedding:0.6b"
    ];

    syncModels = false;
  };

  services.open-webui = {
    enable = true;
    host = "0.0.0.0";
    port = webuiPort;
    environment = {
      ANONYMIZED_TELEMETRY = "False";
      DO_NOT_TRACK = "True";
      SCARF_NO_ANALYTICS = "True";

      OLLAMA_BASE_URL = "http://127.0.0.1:${toString ollamaPort}";
      ENABLE_OPENAI_API = "False";
      RAG_EMBEDDING_ENGINE = "ollama";
      RAG_EMBEDDING_MODEL = "qwen3-embedding:0.6b";

      WEBUI_AUTH = "True";
    };
  };

  systemd.services.open-webui = {
    wants = [ "ollama.service" ];
    after = [ "ollama.service" ];
  };

  environment.systemPackages = with pkgs; [
    llama-cpp-vulkan
    whisper-cpp-vulkan
    stable-diffusion-cpp-vulkan
    piper-tts
    aider-chat
    python3Packages.huggingface-hub
    llmfit

    nvtop
    amdgpu_top
    rocmPackages.rocminfo
    rocmPackages.rocm-smi
    vulkan-tools
  ];

  environment.sessionVariables.OLLAMA_API_BASE = "http://127.0.0.1:${toString ollamaPort}";

}
