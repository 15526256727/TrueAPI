<template>
  <!-- Custom Home Content: Full Page Mode -->
  <div v-if="homeContent" class="min-h-screen">
    <!-- iframe mode -->
    <iframe
      v-if="isHomeContentUrl"
      :src="homeContent.trim()"
      class="h-screen w-full border-0"
      allowfullscreen
    ></iframe>
    <!-- HTML mode - SECURITY: homeContent is admin-only setting, XSS risk is acceptable -->
    <div v-else v-html="homeContent"></div>
  </div>

  <!-- Default Home Page -->
  <div
    v-else
    ref="pageRef"
    class="relative flex min-h-screen flex-col overflow-hidden bg-gradient-to-br from-gray-50 via-primary-50/20 to-gray-100 dark:from-[#040810] dark:via-[#060d18] dark:to-[#040810]"
  >
    <!-- ═══════════════ Background Layer ═══════════════ -->
    <div class="pointer-events-none fixed inset-0 overflow-hidden">
      <!-- Canvas particle system -->
      <canvas ref="canvasRef" class="absolute inset-0 h-full w-full opacity-60 dark:opacity-100"></canvas>

      <!-- Gradient orbs that drift -->
      <div class="orb orb-1 animate-orb-drift"></div>
      <div class="orb orb-2 animate-orb-drift-reverse"></div>
      <div class="orb orb-3 animate-float-slow"></div>

      <!-- Mesh grid overlay -->
      <div class="absolute inset-0 bg-[linear-gradient(rgba(0,166,183,0.02)_1px,transparent_1px),linear-gradient(90deg,rgba(0,166,183,0.02)_1px,transparent_1px)] bg-[size:80px_80px] dark:bg-[linear-gradient(rgba(0,166,183,0.04)_1px,transparent_1px),linear-gradient(90deg,rgba(0,166,183,0.04)_1px,transparent_1px)]"></div>

      <!-- Hero radial glow -->
      <div class="absolute inset-0 bg-gradient-hero-light dark:bg-gradient-hero-dark"></div>
    </div>

    <!-- ═══════════════ Header ═══════════════ -->
    <header class="relative z-20 px-6 py-5">
      <nav class="mx-auto flex max-w-6xl items-center justify-between">
        <!-- Logo -->
        <div class="flex items-center">
          <div
            class="site-logo-frame"
            :class="usesDefaultLogo ? 'site-logo-frame-wide' : 'site-logo-frame-square'"
          >
            <img :src="displayedSiteLogo" :alt="siteName" class="site-logo-frame-image" />
          </div>
        </div>

        <!-- Nav Actions -->
        <div class="flex items-center gap-2">
          <LocaleSwitcher />

          <a
            v-if="docUrl"
            :href="docUrl"
            target="_blank"
            rel="noopener noreferrer"
            class="nav-icon-btn"
            :title="t('home.viewDocs')"
          >
            <Icon name="book" size="md" />
          </a>

          <button
            @click="toggleTheme"
            class="nav-icon-btn"
            :title="isDark ? t('home.switchToLight') : t('home.switchToDark')"
          >
            <Icon v-if="isDark" name="sun" size="md" />
            <Icon v-else name="moon" size="md" />
          </button>

          <!-- Login / Dashboard Button -->
          <router-link
            v-if="isAuthenticated"
            :to="dashboardPath"
            class="nav-dashboard-btn"
          >
            <span class="nav-dashboard-btn-icon">{{ userInitial }}</span>
            <span class="nav-dashboard-btn-text">{{ t('home.dashboard') }}</span>
            <svg class="h-3 w-3 text-gray-400" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2">
              <path stroke-linecap="round" stroke-linejoin="round" d="M4.5 19.5l15-15m0 0H8.25m11.25 0v11.25" />
            </svg>
          </router-link>
          <router-link
            v-else
            to="/login"
            class="nav-login-btn"
          >
            {{ t('home.login') }}
          </router-link>
        </div>
      </nav>
    </header>

    <!-- ═══════════════ Main Content ═══════════════ -->
    <main class="relative z-10 flex-1 px-6">
      <div class="mx-auto max-w-6xl">

        <!-- ─── Hero Section ─── -->
        <section class="hero-section mb-20 flex flex-col items-center justify-between gap-12 pt-8 lg:flex-row lg:gap-16 lg:pt-16">
          <!-- Left: Text Content -->
          <div ref="heroTextRef" class="flex-1 text-center lg:text-left hero-text-animate">
            <!-- Eyebrow tag -->
            <div class="mb-6 inline-flex items-center gap-2 rounded-full border border-primary-200/50 bg-primary-50/50 px-4 py-1.5 dark:border-primary-800/30 dark:bg-primary-950/30">
              <span class="relative flex h-2 w-2">
                <span class="absolute inline-flex h-full w-full animate-ping rounded-full bg-primary-400 opacity-75"></span>
                <span class="relative inline-flex h-2 w-2 rounded-full bg-primary-500"></span>
              </span>
              <span class="text-xs font-medium tracking-wide text-primary-700 dark:text-primary-300">{{ t('home.tags.subscriptionToApi') }}</span>
            </div>

            <h1 class="mb-5 text-4xl font-extrabold leading-[1.1] tracking-tight text-gray-900 dark:text-white md:text-5xl lg:text-6xl xl:text-7xl">
              <span class="hero-title-gradient">{{ siteName }}</span>
            </h1>
            <p class="mb-10 text-lg leading-relaxed text-gray-500 dark:text-dark-300 md:text-xl lg:max-w-lg">
              {{ siteSubtitle }}
            </p>

            <!-- CTA Area -->
            <div class="flex flex-col items-center gap-4 sm:flex-row lg:justify-start">
              <router-link
                :to="isAuthenticated ? dashboardPath : '/login'"
                class="hero-cta-btn group"
              >
                <span>{{ isAuthenticated ? t('home.goToDashboard') : t('home.getStarted') }}</span>
                <svg class="h-4 w-4 transition-transform duration-300 group-hover:translate-x-1" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2.5">
                  <path stroke-linecap="round" stroke-linejoin="round" d="M13.5 4.5L21 12m0 0l-7.5 7.5M21 12H3" />
                </svg>
              </router-link>

              <!-- Feature tags inline -->
              <div class="flex items-center gap-3 text-sm text-gray-400 dark:text-dark-400">
                <span class="flex items-center gap-1.5">
                  <Icon name="shield" size="sm" class="text-primary-500/70" />
                  {{ t('home.tags.stickySession') }}
                </span>
                <span class="h-3 w-px bg-gray-300 dark:bg-dark-600"></span>
                <span class="flex items-center gap-1.5">
                  <Icon name="chart" size="sm" class="text-primary-500/70" />
                  {{ t('home.tags.realtimeBilling') }}
                </span>
              </div>
            </div>
          </div>

          <!-- Right: Terminal Animation -->
          <div ref="heroTerminalRef" class="flex flex-1 justify-center lg:justify-end hero-terminal-animate">
            <div class="terminal-container">
              <!-- Ambient glow behind terminal -->
              <div class="terminal-ambient-glow"></div>
              <div class="terminal-window">
                <!-- Window header -->
                <div class="terminal-header">
                  <div class="terminal-buttons">
                    <span class="btn-close"></span>
                    <span class="btn-minimize"></span>
                    <span class="btn-maximize"></span>
                  </div>
                  <span class="terminal-title">api-gateway</span>
                  <div class="terminal-header-dots">
                    <span></span><span></span><span></span>
                  </div>
                </div>
                <!-- Terminal content -->
                <div class="terminal-body">
                  <div class="code-line line-1">
                    <span class="code-prompt">$</span>
                    <span class="code-cmd">curl</span>
                    <span class="code-flag">-X POST</span>
                    <span class="code-url">/v1/messages</span>
                  </div>
                  <div class="code-line line-2">
                    <span class="code-comment"># Routing to optimal upstream...</span>
                  </div>
                  <div class="code-line line-3">
                    <span class="code-meta">← <span class="text-primary-400">200</span> <span class="text-emerald-400">OK</span> <span class="text-dark-400">142ms</span></span>
                  </div>
                  <div class="code-line line-4">
                    <span class="code-response">{ "model": "claude-sonnet-4", "content": "Hello!" }</span>
                  </div>
                  <div class="code-line line-5">
                    <span class="code-prompt">$</span>
                    <span class="cursor"></span>
                  </div>
                </div>
                <!-- Bottom status bar -->
                <div class="terminal-status-bar">
                  <span class="flex items-center gap-1.5">
                    <span class="h-1.5 w-1.5 rounded-full bg-emerald-400"></span>
                    <span>connected</span>
                  </span>
                  <span>latency: 42ms</span>
                </div>
              </div>
            </div>
          </div>
        </section>

        <!-- ─── Features Grid ─── -->
        <section ref="featuresRef" class="mb-20">
          <div class="grid gap-5 md:grid-cols-3">
            <!-- Feature 1 -->
            <div class="feature-card group" :class="{ 'reveal-visible': featuresVisible }" style="--reveal-delay: 0s">
              <div class="feature-card-icon from-blue-500 to-blue-600 shadow-blue-500/25">
                <Icon name="server" size="lg" class="text-white" />
              </div>
              <h3 class="mb-2 text-base font-semibold text-gray-900 dark:text-white">
                {{ t('home.features.unifiedGateway') }}
              </h3>
              <p class="text-sm leading-relaxed text-gray-500 dark:text-dark-400">
                {{ t('home.features.unifiedGatewayDesc') }}
              </p>
              <div class="feature-card-glow"></div>
            </div>

            <!-- Feature 2 -->
            <div class="feature-card group" :class="{ 'reveal-visible': featuresVisible }" style="--reveal-delay: 0.1s">
              <div class="feature-card-icon from-primary-500 to-primary-600 shadow-primary-500/25">
                <svg class="h-6 w-6 text-white" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.5">
                  <path stroke-linecap="round" stroke-linejoin="round" d="M18 18.72a9.094 9.094 0 003.741-.479 3 3 0 00-4.682-2.72m.94 3.198l.001.031c0 .225-.012.447-.037.666A11.944 11.944 0 0112 21c-2.17 0-4.207-.576-5.963-1.584A6.062 6.062 0 016 18.719m12 0a5.971 5.971 0 00-.941-3.197m0 0A5.995 5.995 0 0012 12.75a5.995 5.995 0 00-5.058 2.772m0 0a3 3 0 00-4.681 2.72 8.986 8.986 0 003.74.477m.94-3.197a5.971 5.971 0 00-.94 3.197M15 6.75a3 3 0 11-6 0 3 3 0 016 0zm6 3a2.25 2.25 0 11-4.5 0 2.25 2.25 0 014.5 0zm-13.5 0a2.25 2.25 0 11-4.5 0 2.25 2.25 0 014.5 0z" />
                </svg>
              </div>
              <h3 class="mb-2 text-base font-semibold text-gray-900 dark:text-white">
                {{ t('home.features.multiAccount') }}
              </h3>
              <p class="text-sm leading-relaxed text-gray-500 dark:text-dark-400">
                {{ t('home.features.multiAccountDesc') }}
              </p>
              <div class="feature-card-glow"></div>
            </div>

            <!-- Feature 3 -->
            <div class="feature-card group" :class="{ 'reveal-visible': featuresVisible }" style="--reveal-delay: 0.2s">
              <div class="feature-card-icon from-violet-500 to-purple-600 shadow-purple-500/25">
                <svg class="h-6 w-6 text-white" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.5">
                  <path stroke-linecap="round" stroke-linejoin="round" d="M2.25 18.75a60.07 60.07 0 0115.797 2.101c.727.198 1.453-.342 1.453-1.096V18.75M3.75 4.5v.75A.75.75 0 013 6h-.75m0 0v-.375c0-.621.504-1.125 1.125-1.125H20.25M2.25 6v9m18-10.5v.75c0 .414.336.75.75.75h.75m-1.5-1.5h.375c.621 0 1.125.504 1.125 1.125v9.75c0 .621-.504 1.125-1.125 1.125h-.375m1.5-1.5H21a.75.75 0 00-.75.75v.75m0 0H3.75m0 0h-.375a1.125 1.125 0 01-1.125-1.125V15m1.5 1.5v-.75A.75.75 0 003 15h-.75M15 10.5a3 3 0 11-6 0 3 3 0 016 0zm3 0h.008v.008H18V10.5zm-12 0h.008v.008H6V10.5z" />
                </svg>
              </div>
              <h3 class="mb-2 text-base font-semibold text-gray-900 dark:text-white">
                {{ t('home.features.balanceQuota') }}
              </h3>
              <p class="text-sm leading-relaxed text-gray-500 dark:text-dark-400">
                {{ t('home.features.balanceQuotaDesc') }}
              </p>
              <div class="feature-card-glow"></div>
            </div>
          </div>
        </section>

        <!-- ─── Supported Providers ─── -->
        <section ref="providersRef" class="mb-20 text-center">
          <h2 class="mb-3 text-2xl font-bold tracking-tight text-gray-900 dark:text-white">
            {{ t('home.providers.title') }}
          </h2>
          <p class="mb-10 text-sm text-gray-500 dark:text-dark-400">
            {{ t('home.providers.description') }}
          </p>

          <div class="flex flex-wrap items-center justify-center gap-3">
            <div
              v-for="provider in providers"
              :key="provider.name"
              class="provider-chip"
              :class="{ 'reveal-visible': providersVisible }"
              :style="{ '--reveal-delay': provider.delay }"
            >
              <div class="provider-chip-icon" :class="provider.iconClass">
                <span class="text-xs font-bold text-white">{{ provider.icon }}</span>
              </div>
              <span class="text-sm font-medium text-gray-700 dark:text-dark-200">{{ provider.name }}</span>
              <span v-if="provider.supported" class="provider-chip-badge">{{ t('home.providers.supported') }}</span>
              <span v-else class="provider-chip-badge-soon">{{ t('home.providers.soon') }}</span>
            </div>
          </div>
        </section>

      </div>
    </main>

    <!-- ═══════════════ Footer ═══════════════ -->
    <footer class="relative z-10 border-t border-gray-200/30 px-6 py-8 dark:border-dark-800/30">
      <div class="mx-auto flex max-w-6xl flex-col items-center justify-center gap-3 text-center sm:flex-row sm:text-left">
        <p class="text-xs text-gray-400 dark:text-dark-500">
          &copy; {{ currentYear }} {{ siteName }}. {{ t('home.footer.allRightsReserved') }}
        </p>
        <span class="hidden h-3 w-px bg-gray-200 dark:bg-dark-700 sm:block"></span>
        <a
          v-if="docUrl"
          :href="docUrl"
          target="_blank"
          rel="noopener noreferrer"
          class="text-xs text-gray-400 transition-colors hover:text-primary-500 dark:text-dark-500 dark:hover:text-primary-400"
        >
          {{ t('home.docs') }}
        </a>
      </div>
    </footer>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, onBeforeUnmount, nextTick } from 'vue'
import { useI18n } from 'vue-i18n'
import { useAuthStore, useAppStore } from '@/stores'
import LocaleSwitcher from '@/components/common/LocaleSwitcher.vue'
import Icon from '@/components/icons/Icon.vue'

const { t } = useI18n()

const authStore = useAuthStore()
const appStore = useAppStore()

// ─── Site settings ───
const siteName = computed(() => appStore.cachedPublicSettings?.site_name || appStore.siteName || 'TrueAPI')
const siteLogo = computed(() => appStore.cachedPublicSettings?.site_logo || appStore.siteLogo || '')
const resolvedSiteLogo = computed(() => siteLogo.value || '/logo.png')
const usesDefaultLogo = computed(() => resolvedSiteLogo.value === '/logo.png')
const siteSubtitle = computed(() => appStore.cachedPublicSettings?.site_subtitle || 'AI API Gateway Console')
const docUrl = computed(() => appStore.cachedPublicSettings?.doc_url || appStore.docUrl || '')
const homeContent = computed(() => appStore.cachedPublicSettings?.home_content || '')

const isHomeContentUrl = computed(() => {
  const content = homeContent.value.trim()
  return content.startsWith('http://') || content.startsWith('https://')
})

// ─── Theme ───
const isDark = ref(document.documentElement.classList.contains('dark'))
const displayedSiteLogo = computed(() =>
  usesDefaultLogo.value && isDark.value ? '/logo-dark.png' : resolvedSiteLogo.value
)

// ─── Auth ───
const isAuthenticated = computed(() => authStore.isAuthenticated)
const isAdmin = computed(() => authStore.isAdmin)
const dashboardPath = computed(() => isAdmin.value ? '/admin/dashboard' : '/dashboard')
const userInitial = computed(() => {
  const user = authStore.user
  if (!user || !user.email) return ''
  return user.email.charAt(0).toUpperCase()
})
const currentYear = computed(() => new Date().getFullYear())

// ─── Providers data ───
const providers = computed(() => [
  { name: t('home.providers.claude'), icon: 'C', iconClass: 'from-orange-400 to-orange-500', supported: true, delay: '0s' },
  { name: 'GPT', icon: 'G', iconClass: 'from-emerald-500 to-emerald-600', supported: true, delay: '0.06s' },
  { name: t('home.providers.gemini'), icon: 'G', iconClass: 'from-blue-500 to-blue-600', supported: true, delay: '0.12s' },
  { name: t('home.providers.antigravity'), icon: 'A', iconClass: 'from-rose-500 to-pink-600', supported: true, delay: '0.18s' },
  { name: t('home.providers.more'), icon: '+', iconClass: 'from-gray-400 to-gray-500', supported: false, delay: '0.24s' }
])

// ─── Theme toggle ───
function toggleTheme() {
  isDark.value = !isDark.value
  document.documentElement.classList.toggle('dark', isDark.value)
  localStorage.setItem('theme', isDark.value ? 'dark' : 'light')
}

function initTheme() {
  const savedTheme = localStorage.getItem('theme')
  if (
    savedTheme === 'dark' ||
    (!savedTheme && window.matchMedia('(prefers-color-scheme: dark)').matches)
  ) {
    isDark.value = true
    document.documentElement.classList.add('dark')
  }
}

// ═══════════════════════════════════════════════
// Scroll reveal (IntersectionObserver)
// ═══════════════════════════════════════════════
const featuresRef = ref<HTMLElement | null>(null)
const providersRef = ref<HTMLElement | null>(null)
const featuresVisible = ref(false)
const providersVisible = ref(false)

let observer: IntersectionObserver | null = null

function setupScrollReveal() {
  observer = new IntersectionObserver(
    (entries) => {
      for (const entry of entries) {
        if (entry.isIntersecting) {
          if (entry.target === featuresRef.value) featuresVisible.value = true
          if (entry.target === providersRef.value) providersVisible.value = true
          observer?.unobserve(entry.target)
        }
      }
    },
    { threshold: 0.15 }
  )
  if (featuresRef.value) observer.observe(featuresRef.value)
  if (providersRef.value) observer.observe(providersRef.value)
}

// ═══════════════════════════════════════════════
// Canvas particle system
// ═══════════════════════════════════════════════
const canvasRef = ref<HTMLCanvasElement | null>(null)
const pageRef = ref<HTMLElement | null>(null)
let animFrameId = 0
let particles: Particle[] = []
let mouseX = -1000
let mouseY = -1000

interface Particle {
  x: number
  y: number
  vx: number
  vy: number
  radius: number
  opacity: number
  hue: number
}

function initCanvas() {
  const canvas = canvasRef.value
  if (!canvas) return
  const ctx = canvas.getContext('2d')
  if (!ctx) return

  function resize() {
    if (!canvas) return
    canvas.width = window.innerWidth
    canvas.height = window.innerHeight
  }
  resize()
  window.addEventListener('resize', resize)

  // Create particles
  const count = Math.min(Math.floor(window.innerWidth / 14), 90)
  particles = Array.from({ length: count }, () => ({
    x: Math.random() * canvas!.width,
    y: Math.random() * canvas!.height,
    vx: (Math.random() - 0.5) * 0.3,
    vy: (Math.random() - 0.5) * 0.3,
    radius: Math.random() * 1.5 + 0.5,
    opacity: Math.random() * 0.5 + 0.1,
    hue: 180 + Math.random() * 20 // teal range
  }))

  function draw() {
    if (!canvas || !ctx) return
    ctx.clearRect(0, 0, canvas.width, canvas.height)

    for (let i = 0; i < particles.length; i++) {
      const p = particles[i]
      p.x += p.vx
      p.y += p.vy

      // Bounce off edges
      if (p.x < 0 || p.x > canvas.width) p.vx *= -1
      if (p.y < 0 || p.y > canvas.height) p.vy *= -1

      // Draw particle
      ctx.beginPath()
      ctx.arc(p.x, p.y, p.radius, 0, Math.PI * 2)
      ctx.fillStyle = `hsla(${p.hue}, 80%, 55%, ${p.opacity})`
      ctx.fill()

      // Draw connections
      for (let j = i + 1; j < particles.length; j++) {
        const q = particles[j]
        const dx = p.x - q.x
        const dy = p.y - q.y
        const dist = Math.sqrt(dx * dx + dy * dy)
        if (dist < 140) {
          ctx.beginPath()
          ctx.moveTo(p.x, p.y)
          ctx.lineTo(q.x, q.y)
          ctx.strokeStyle = `hsla(185, 70%, 50%, ${(1 - dist / 140) * 0.12})`
          ctx.lineWidth = 0.5
          ctx.stroke()
        }
      }

      // Mouse interaction: gentle repulsion
      const mdx = p.x - mouseX
      const mdy = p.y - mouseY
      const mdist = Math.sqrt(mdx * mdx + mdy * mdy)
      if (mdist < 150 && mdist > 0) {
        const force = (150 - mdist) / 150 * 0.02
        p.vx += (mdx / mdist) * force
        p.vy += (mdy / mdist) * force
      }

      // Dampen velocity
      p.vx *= 0.999
      p.vy *= 0.999
    }

    animFrameId = requestAnimationFrame(draw)
  }

  draw()
}

function handleMouseMove(e: MouseEvent) {
  mouseX = e.clientX
  mouseY = e.clientY
}

// ═══════════════════════════════════════════════
// Lifecycle
// ═══════════════════════════════════════════════
onMounted(async () => {
  initTheme()
  authStore.checkAuth()
  if (!appStore.publicSettingsLoaded) {
    appStore.fetchPublicSettings()
  }

  await nextTick()
  initCanvas()
  setupScrollReveal()
  document.addEventListener('mousemove', handleMouseMove)
})

onBeforeUnmount(() => {
  cancelAnimationFrame(animFrameId)
  observer?.disconnect()
  document.removeEventListener('mousemove', handleMouseMove)
})
</script>

<style scoped>
/* ═══════════════════════════════════════════════
   Background Orbs
   ═══════════════════════════════════════════════ */
.orb {
  position: absolute;
  border-radius: 50%;
  filter: blur(80px);
  pointer-events: none;
}
.orb-1 {
  width: 500px;
  height: 500px;
  top: -15%;
  right: -10%;
  background: radial-gradient(circle, rgba(0, 166, 183, 0.12) 0%, transparent 70%);
}
.dark .orb-1 {
  background: radial-gradient(circle, rgba(0, 166, 183, 0.18) 0%, transparent 70%);
}
.orb-2 {
  width: 400px;
  height: 400px;
  bottom: -10%;
  left: -8%;
  background: radial-gradient(circle, rgba(14, 116, 144, 0.1) 0%, transparent 70%);
}
.dark .orb-2 {
  background: radial-gradient(circle, rgba(14, 116, 144, 0.15) 0%, transparent 70%);
}
.orb-3 {
  width: 300px;
  height: 300px;
  top: 40%;
  left: 50%;
  background: radial-gradient(circle, rgba(99, 102, 241, 0.06) 0%, transparent 70%);
}
.dark .orb-3 {
  background: radial-gradient(circle, rgba(99, 102, 241, 0.1) 0%, transparent 70%);
}

/* ═══════════════════════════════════════════════
   Navigation
   ═══════════════════════════════════════════════ */
.nav-icon-btn {
  @apply rounded-lg p-2 text-gray-400 transition-all duration-200;
  @apply hover:bg-gray-100/80 hover:text-gray-600;
  @apply dark:text-dark-400 dark:hover:bg-dark-800/80 dark:hover:text-white;
}
.nav-dashboard-btn {
  @apply inline-flex items-center gap-1.5 rounded-full py-1 pl-1 pr-2.5;
  @apply bg-gray-900 transition-all duration-200 hover:bg-gray-800;
  @apply dark:bg-white/10 dark:backdrop-blur-sm dark:hover:bg-white/15;
  @apply border border-transparent dark:border-white/5;
}
.nav-dashboard-btn-icon {
  @apply flex h-5 w-5 items-center justify-center rounded-full;
  @apply bg-gradient-to-br from-primary-400 to-primary-600 text-[10px] font-semibold text-white;
}
.nav-dashboard-btn-text {
  @apply text-xs font-medium text-white;
}
.nav-login-btn {
  @apply inline-flex items-center rounded-full px-4 py-1.5 text-xs font-medium;
  @apply bg-gray-900 text-white transition-all duration-200 hover:bg-gray-800;
  @apply dark:bg-white/10 dark:text-white dark:backdrop-blur-sm dark:hover:bg-white/15;
  @apply border border-transparent dark:border-white/5;
}

/* ═══════════════════════════════════════════════
   Hero Section
   ═══════════════════════════════════════════════ */
.hero-title-gradient {
  background: linear-gradient(135deg, #111827 0%, #1f2937 50%, #0e7490 100%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}
.dark .hero-title-gradient {
  background: linear-gradient(135deg, #f9fafb 0%, #e5e7eb 40%, #22d3ee 100%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

.hero-text-animate {
  animation: heroFadeUp 0.8s ease-out both;
}
.hero-terminal-animate {
  animation: heroFadeUp 0.8s 0.2s ease-out both;
}

@keyframes heroFadeUp {
  from {
    opacity: 0;
    transform: translateY(30px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.hero-cta-btn {
  @apply relative inline-flex items-center gap-2 overflow-hidden rounded-xl px-7 py-3.5 text-sm font-semibold text-white;
  background: linear-gradient(135deg, #00a6b7 0%, #0e7490 100%);
  transition: all 0.3s ease;
}
.hero-cta-btn::before {
  content: '';
  position: absolute;
  inset: 0;
  background: linear-gradient(135deg, #0e7490 0%, #155e75 100%);
  opacity: 0;
  transition: opacity 0.3s ease;
}
.hero-cta-btn:hover::before {
  opacity: 1;
}
.hero-cta-btn:hover {
  box-shadow: 0 0 30px rgba(0, 166, 183, 0.35), 0 0 60px rgba(0, 166, 183, 0.15);
  transform: translateY(-1px);
}
.hero-cta-btn span,
.hero-cta-btn svg {
  position: relative;
  z-index: 1;
}

/* ═══════════════════════════════════════════════
   Terminal
   ═══════════════════════════════════════════════ */
.terminal-container {
  position: relative;
  display: inline-block;
}

.terminal-ambient-glow {
  position: absolute;
  inset: -40px;
  background: radial-gradient(ellipse at center, rgba(0, 166, 183, 0.08) 0%, transparent 70%);
  border-radius: 50%;
  pointer-events: none;
  z-index: -1;
}
.dark .terminal-ambient-glow {
  background: radial-gradient(ellipse at center, rgba(0, 166, 183, 0.15) 0%, transparent 70%);
}

.terminal-window {
  width: 440px;
  background: linear-gradient(160deg, #141c2b 0%, #0c1220 100%);
  border-radius: 14px;
  border: 1px solid rgba(255, 255, 255, 0.06);
  box-shadow:
    0 25px 50px -12px rgba(0, 0, 0, 0.5),
    0 0 0 1px rgba(0, 166, 183, 0.12),
    0 0 60px rgba(0, 166, 183, 0.06);
  overflow: hidden;
  transform: perspective(1200px) rotateX(2deg) rotateY(-2deg);
  transition: transform 0.5s cubic-bezier(0.23, 1, 0.32, 1), box-shadow 0.5s ease;
  animation: terminalGlow 4s ease-in-out infinite alternate;
}

.terminal-window:hover {
  transform: perspective(1200px) rotateX(0deg) rotateY(0deg) translateY(-6px);
  box-shadow:
    0 30px 60px -15px rgba(0, 0, 0, 0.5),
    0 0 0 1px rgba(0, 166, 183, 0.25),
    0 0 80px rgba(0, 166, 183, 0.12);
}

.terminal-header {
  display: flex;
  align-items: center;
  padding: 12px 16px;
  background: rgba(20, 28, 43, 0.9);
  border-bottom: 1px solid rgba(255, 255, 255, 0.04);
}

.terminal-buttons {
  display: flex;
  gap: 7px;
}
.terminal-buttons span {
  width: 11px;
  height: 11px;
  border-radius: 50%;
}
.btn-close { background: #ef4444; }
.btn-minimize { background: #eab308; }
.btn-maximize { background: #22c55e; }

.terminal-title {
  flex: 1;
  text-align: center;
  font-size: 11px;
  font-family: ui-monospace, 'Fira Code', monospace;
  color: #475569;
  letter-spacing: 0.5px;
}

.terminal-header-dots {
  display: flex;
  gap: 3px;
}
.terminal-header-dots span {
  width: 3px;
  height: 3px;
  border-radius: 50%;
  background: #334155;
}

.terminal-body {
  padding: 20px 24px;
  font-family: ui-monospace, 'Fira Code', 'JetBrains Mono', monospace;
  font-size: 13px;
  line-height: 2.2;
}

.code-line {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
  opacity: 0;
  animation: line-appear 0.5s ease forwards;
}
.line-1 { animation-delay: 0.3s; }
.line-2 { animation-delay: 1.2s; }
.line-3 { animation-delay: 2s; }
.line-4 { animation-delay: 2.6s; }
.line-5 { animation-delay: 3.2s; }

@keyframes line-appear {
  from { opacity: 0; transform: translateY(6px); filter: blur(2px); }
  to { opacity: 1; transform: translateY(0); filter: blur(0); }
}

.code-prompt { color: #22c55e; font-weight: bold; }
.code-cmd { color: #38bdf8; }
.code-flag { color: #a78bfa; }
.code-url { color: #22d3ee; }
.code-comment { color: #475569; font-style: italic; font-size: 12px; }
.code-meta { color: #94a3b8; font-size: 12px; }
.code-response { color: #fbbf24; font-size: 12px; }

.cursor {
  display: inline-block;
  width: 8px;
  height: 15px;
  background: #22c55e;
  animation: blink 1s step-end infinite;
  box-shadow: 0 0 8px rgba(34, 197, 94, 0.4);
}

@keyframes blink {
  0%, 50% { opacity: 1; }
  51%, 100% { opacity: 0; }
}

.terminal-status-bar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 6px 16px;
  font-size: 10px;
  font-family: ui-monospace, monospace;
  color: #475569;
  background: rgba(15, 23, 42, 0.6);
  border-top: 1px solid rgba(255, 255, 255, 0.03);
}

/* ═══════════════════════════════════════════════
   Feature Cards
   ═══════════════════════════════════════════════ */
.feature-card {
  @apply relative overflow-hidden rounded-2xl p-6;
  @apply border border-gray-200/60 bg-white/70 backdrop-blur-sm;
  @apply dark:border-dark-700/40 dark:bg-dark-800/40;
  @apply transition-all duration-500;
  opacity: 0;
  transform: translateY(30px);
  transition: opacity 0.6s ease, transform 0.6s ease, box-shadow 0.4s ease, border-color 0.4s ease;
  transition-delay: var(--reveal-delay, 0s);
}
.feature-card.reveal-visible {
  opacity: 1;
  transform: translateY(0);
}
.feature-card:hover {
  @apply shadow-card-elevated;
  @apply border-primary-300/40 dark:border-primary-700/30;
  transform: translateY(-4px);
}

.feature-card-icon {
  @apply mb-5 flex h-12 w-12 items-center justify-center rounded-xl shadow-lg;
  @apply transition-transform duration-300;
}
.feature-card:hover .feature-card-icon {
  transform: scale(1.1);
}

.feature-card-glow {
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  height: 1px;
  background: linear-gradient(90deg, transparent, rgba(0, 166, 183, 0) 20%, rgba(0, 166, 183, 0.3) 50%, rgba(0, 166, 183, 0) 80%, transparent);
  opacity: 0;
  transition: opacity 0.4s ease;
}
.feature-card:hover .feature-card-glow {
  opacity: 1;
}

/* ═══════════════════════════════════════════════
   Provider Chips
   ═══════════════════════════════════════════════ */
.provider-chip {
  @apply flex items-center gap-2.5 rounded-xl px-5 py-3;
  @apply border border-gray-200/60 bg-white/60 backdrop-blur-sm;
  @apply dark:border-dark-700/40 dark:bg-dark-800/40;
  @apply ring-1 ring-primary-500/10;
  @apply transition-all duration-300;
  opacity: 0;
  transform: translateY(20px) scale(0.95);
  transition: opacity 0.5s ease, transform 0.5s ease, box-shadow 0.3s ease, border-color 0.3s ease;
  transition-delay: var(--reveal-delay, 0s);
}
.provider-chip.reveal-visible {
  opacity: 1;
  transform: translateY(0) scale(1);
}
.provider-chip:hover {
  @apply shadow-glow-sm;
  @apply border-primary-300/50 dark:border-primary-700/40;
  transform: translateY(-2px) scale(1.02);
}

.provider-chip-icon {
  @apply flex h-8 w-8 items-center justify-center rounded-lg bg-gradient-to-br;
  @apply transition-transform duration-300;
}
.provider-chip:hover .provider-chip-icon {
  transform: scale(1.1);
}

.provider-chip-badge {
  @apply rounded px-1.5 py-0.5 text-[10px] font-medium;
  @apply bg-primary-50 text-primary-600 dark:bg-primary-900/30 dark:text-primary-400;
}
.provider-chip-badge-soon {
  @apply rounded px-1.5 py-0.5 text-[10px] font-medium;
  @apply bg-gray-100 text-gray-400 dark:bg-dark-700 dark:text-dark-500;
}

/* ═══════════════════════════════════════════════
   Responsive
   ═══════════════════════════════════════════════ */
@media (max-width: 768px) {
  .terminal-window {
    width: 100%;
    max-width: 360px;
  }
  .hero-title-gradient {
    background-size: 100% 100%;
  }
}

@media (prefers-reduced-motion: reduce) {
  .hero-text-animate,
  .hero-terminal-animate {
    animation: none;
  }
  .feature-card,
  .provider-chip {
    opacity: 1;
    transform: none;
    transition: none;
  }
  .orb {
    animation: none;
  }
}
</style>
