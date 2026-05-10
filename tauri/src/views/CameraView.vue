<template>
  <div class="camera-container" ref="containerRef">
    <!-- Feed de la cámara en fullscreen -->
    <video
      ref="videoRef"
      class="camera-feed"
      autoplay
      playsinline
      muted
    ></video>

    <!-- Overlay de estado (solo visible durante inicialización o error) -->
    <transition name="fade">
      <div v-if="state !== 'streaming'" class="camera-overlay">
        <div class="overlay-content">
          <!-- Inicializando -->
          <template v-if="state === 'initializing'">
            <div class="spinner"></div>
            <p class="overlay-text">Iniciando cámara...</p>
          </template>

          <!-- Error -->
          <template v-if="state === 'error'">
            <div class="error-icon">⚠</div>
            <p class="overlay-text">{{ errorMessage }}</p>
            <button class="retry-button" @click="initCamera">
              Reintentar
            </button>
          </template>

          <!-- Sin permisos -->
          <template v-if="state === 'denied'">
            <div class="error-icon">🔒</div>
            <p class="overlay-text">Acceso a la cámara denegado</p>
            <p class="overlay-subtext">
              Permite el acceso a la cámara en la configuración del sistema.
            </p>
          </template>
        </div>
      </div>
    </transition>
  </div>
</template>

<script setup>
import { ref, onMounted, onBeforeUnmount } from 'vue';

// ── Refs ──
const videoRef = ref(null);
const containerRef = ref(null);
const state = ref('initializing'); // 'initializing' | 'streaming' | 'error' | 'denied'
const errorMessage = ref('');
const devices = ref([]);
const selectedDeviceId = ref('');
let mediaStream = null;

// ── Cargar dispositivos disponibles ──
async function loadDevices() {
  try {
    // Pedir permiso básico para obtener los labels de los dispositivos
    const tempStream = await navigator.mediaDevices.getUserMedia({ video: true, audio: false });
    tempStream.getTracks().forEach(track => track.stop());

    const allDevices = await navigator.mediaDevices.enumerateDevices();
    devices.value = allDevices.filter(d => d.kind === 'videoinput');
    
    // Auto-seleccionar DroidCam si existe, o la primera cámara disponible
    if (devices.value.length > 0 && !selectedDeviceId.value) {
      const droidCam = devices.value.find(d => d.label.toLowerCase().includes('droidcam'));
      selectedDeviceId.value = droidCam ? droidCam.deviceId : devices.value[0].deviceId;
    }
  } catch (err) {
    console.warn("No se pudieron cargar los dispositivos:", err);
  }
}

// ── Inicializar cámara ──
async function initCamera() {
  state.value = 'initializing';
  errorMessage.value = '';

  try {
    // Detener stream anterior si existe
    stopCamera();

    // Configuración flexible para evitar el error de pantalla verde con DroidCam
    const constraints = {
      video: selectedDeviceId.value ? { deviceId: { exact: selectedDeviceId.value } } : true,
      audio: false,
    };

    // Solicitar acceso a la cámara
    mediaStream = await navigator.mediaDevices.getUserMedia(constraints);

    // Asignar al elemento video
    if (videoRef.value) {
      videoRef.value.srcObject = mediaStream;

      // Esperar a que el video esté listo
      await new Promise((resolve, reject) => {
        videoRef.value.onloadedmetadata = resolve;
        videoRef.value.onerror = reject;
        // Timeout de seguridad
        setTimeout(reject, 10000);
      });

      await videoRef.value.play();
      state.value = 'streaming';
    }
  } catch (err) {
    console.error('[Spirit Camera]', err);

    if (err.name === 'NotAllowedError' || err.name === 'PermissionDeniedError') {
      state.value = 'denied';
    } else if (err.name === 'NotFoundError' || err.name === 'DevicesNotFoundError') {
      state.value = 'error';
      errorMessage.value = 'No se encontró ninguna cámara conectada.';
    } else if (err.name === 'NotReadableError' || err.name === 'TrackStartError') {
      state.value = 'error';
      errorMessage.value = 'La cámara está siendo usada por otra aplicación.';
    } else {
      state.value = 'error';
      errorMessage.value = `Error al acceder a la cámara: ${err.message}`;
    }
  }
}

// ── Detener cámara ──
function stopCamera() {
  if (mediaStream) {
    mediaStream.getTracks().forEach((track) => track.stop());
    mediaStream = null;
  }
  if (videoRef.value) {
    videoRef.value.srcObject = null;
  }
}

// ── Lifecycle ──
onMounted(async () => {
  await loadDevices();
  await initCamera();
});

onBeforeUnmount(() => {
  stopCamera();
});
</script>

<style scoped>
.camera-container {
  position: fixed;
  inset: 0;
  width: 100vw;
  height: 100vh;
  overflow: hidden;
  background: #000;
}

.camera-feed {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}

/* ── Overlay ── */
.camera-overlay {
  position: absolute;
  inset: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  background: rgba(0, 0, 0, 0.85);
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  z-index: 10;
}

.overlay-content {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 1.25rem;
  text-align: center;
  padding: 2rem;
}

.overlay-text {
  font-size: 1.125rem;
  font-weight: 500;
  color: rgba(255, 255, 255, 0.9);
  letter-spacing: 0.02em;
}

.overlay-subtext {
  font-size: 0.875rem;
  color: rgba(255, 255, 255, 0.5);
  max-width: 320px;
  line-height: 1.5;
}

/* ── Spinner ── */
.spinner {
  width: 40px;
  height: 40px;
  border: 3px solid rgba(255, 255, 255, 0.1);
  border-top-color: rgba(255, 255, 255, 0.8);
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

/* ── Error icon ── */
.error-icon {
  font-size: 2.5rem;
  line-height: 1;
}

/* ── Retry button ── */
.retry-button {
  margin-top: 0.5rem;
  padding: 0.625rem 1.5rem;
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 8px;
  background: rgba(255, 255, 255, 0.08);
  color: rgba(255, 255, 255, 0.9);
  font-family: 'Inter', sans-serif;
  font-size: 0.875rem;
  font-weight: 500;
  cursor: pointer;
  transition: all 0.2s ease;
  letter-spacing: 0.02em;
}

.retry-button:hover {
  background: rgba(255, 255, 255, 0.15);
  border-color: rgba(255, 255, 255, 0.35);
}

.retry-button:active {
  transform: scale(0.97);
}

/* ── Fade transition ── */
.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.4s ease;
}

.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}
</style>
