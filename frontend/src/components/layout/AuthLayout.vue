<template>
  <div class="auth-shell">
    <aside class="auth-brand-panel">
      <RouterLink to="/home" class="auth-brand-link" :aria-label="siteName">
        <span class="auth-brand-mark" :class="usesDefaultBrandLogo ? 'auth-brand-mark-wide' : 'auth-brand-mark-compact'">
          <img :src="brandLogoSrc" :alt="siteName" class="auth-logo-image" />
        </span>
      </RouterLink>

      <div
        class="auth-brand-stage auth-people-stage"
        :class="characterStageClasses"
        :style="characterStageStyle"
        aria-label="TrueAPI brand characters"
      >
        <div class="auth-people-aura" aria-hidden="true"></div>
        <div class="auth-people-signal auth-people-signal-top" aria-hidden="true"></div>
        <div class="auth-people-signal auth-people-signal-bottom" aria-hidden="true"></div>

        <button
          v-for="character in authCharacters"
          :key="character.id"
          type="button"
          class="auth-person"
          :class="[character.className, { 'is-active': activeCharacter === character.id }]"
          :aria-label="character.label"
          :aria-pressed="activeCharacter === character.id"
          @click="selectAuthCharacter(character.id)"
        >
          <span class="auth-person-shine" aria-hidden="true"></span>
          <span class="auth-person-face" aria-hidden="true">
            <span class="auth-person-eyes">
              <span class="auth-person-eye"></span>
              <span class="auth-person-eye"></span>
            </span>
            <span class="auth-person-mouth"></span>
          </span>
        </button>

        <div class="auth-people-ground" aria-hidden="true"></div>
      </div>

      <div class="auth-brand-footer">
        <RouterLink to="/legal/usage-policy">使用政策</RouterLink>
        <RouterLink to="/legal/terms">服务条款</RouterLink>
      </div>
    </aside>

    <main class="auth-form-panel">
      <div class="auth-form-inner">
        <div class="auth-mobile-brand">
          <span class="auth-mobile-logo" :class="usesDefaultBrandLogo ? 'auth-mobile-logo-wide' : 'auth-mobile-logo-compact'">
            <img :src="mobileLogoSrc" :alt="siteName" class="h-full w-full object-contain" />
          </span>
          <span v-if="!usesDefaultBrandLogo" class="min-w-0 text-base font-semibold text-slate-950 dark:text-white">{{ siteName }}</span>
        </div>

        <div class="auth-card">
          <slot />
        </div>

        <div class="mt-6 text-center text-sm">
          <slot name="footer" />
        </div>

        <div class="mt-8 text-center text-xs text-gray-400 dark:text-dark-500">
          &copy; {{ currentYear }} {{ siteName }}. All rights reserved.
        </div>
      </div>
    </main>
  </div>
</template>

<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { useAppStore } from '@/stores'
import { sanitizeUrl } from '@/utils/url'

const appStore = useAppStore()

const authCharacters = [
  { id: 'core', className: 'auth-person-core', label: 'TrueAPI core character' },
  { id: 'route', className: 'auth-person-route', label: 'TrueAPI routing character' },
  { id: 'model', className: 'auth-person-model', label: 'TrueAPI model character' },
  { id: 'meter', className: 'auth-person-meter', label: 'TrueAPI usage character' }
] as const

type AuthCharacterId = (typeof authCharacters)[number]['id']

const siteName = computed(() => appStore.siteName || 'TrueAPI')
const siteLogo = computed(() => sanitizeUrl(appStore.siteLogo || '', { allowRelative: true, allowDataUrl: true }))
const resolvedLogo = computed(() => siteLogo.value || '/logo.png')
const usesDefaultBrandLogo = computed(() => resolvedLogo.value === '/logo.png')
const isDark = ref(document.documentElement.classList.contains('dark'))
const activeCharacter = ref<AuthCharacterId | null>(null)
const characterStageStyle = ref<Record<string, string>>(createDefaultCharacterStyle())
const isTyping = ref(false)
const isLookingAtEachOther = ref(false)
const isPurplePeeking = ref(false)
const isPurpleBlinking = ref(false)
const isBlackBlinking = ref(false)
const passwordLength = ref(0)
const passwordVisible = ref(false)
const brandLogoSrc = computed(() => (usesDefaultBrandLogo.value ? '/logo-dark.png' : resolvedLogo.value))
const mobileLogoSrc = computed(() =>
  usesDefaultBrandLogo.value && isDark.value ? '/logo-dark.png' : resolvedLogo.value
)

const currentYear = computed(() => new Date().getFullYear())
const isHidingPassword = computed(() => passwordLength.value > 0 && !passwordVisible.value)
const isShowingPassword = computed(() => passwordLength.value > 0 && passwordVisible.value)
const characterStageClasses = computed(() => ({
  'is-typing': isTyping.value,
  'is-hiding-password': isHidingPassword.value,
  'is-showing-password': isShowingPassword.value,
  'is-looking-at-each-other': isLookingAtEachOther.value,
  'is-purple-peeking': isPurplePeeking.value,
  'is-purple-blinking': isPurpleBlinking.value,
  'is-black-blinking': isBlackBlinking.value
}))

let lastMouseX = typeof window === 'undefined' ? 0 : window.innerWidth / 2
let lastMouseY = typeof window === 'undefined' ? 0 : window.innerHeight / 2
let lookingTimer: ReturnType<typeof setTimeout> | null = null
let peekTimer: ReturnType<typeof setTimeout> | null = null
let peekReleaseTimer: ReturnType<typeof setTimeout> | null = null
let purpleBlinkTimer: ReturnType<typeof setTimeout> | null = null
let purpleBlinkReleaseTimer: ReturnType<typeof setTimeout> | null = null
let blackBlinkTimer: ReturnType<typeof setTimeout> | null = null
let blackBlinkReleaseTimer: ReturnType<typeof setTimeout> | null = null
let peekLoopActive = false

function selectAuthCharacter(id: AuthCharacterId): void {
  activeCharacter.value = activeCharacter.value === id ? null : id
}

function createDefaultCharacterStyle(): Record<string, string> {
  return authCharacters.reduce<Record<string, string>>((vars, character) => {
    vars[`--${character.id}-face-x`] = '0px'
    vars[`--${character.id}-face-y`] = '0px'
    vars[`--${character.id}-pupil-x`] = '0px'
    vars[`--${character.id}-pupil-y`] = '0px'
    vars[`--${character.id}-skew`] = '0deg'
    return vars
  }, {})
}

function clamp(value: number, min: number, max: number): number {
  return Math.max(min, Math.min(max, value))
}

function calculateCharacterMotion(element: HTMLElement, mouseX: number, mouseY: number) {
  const rect = element.getBoundingClientRect()
  const centerX = rect.left + rect.width / 2
  const centerY = rect.top + rect.height / 3
  const deltaX = mouseX - centerX
  const deltaY = mouseY - centerY
  const distance = Math.min(Math.hypot(deltaX, deltaY), 5)
  const angle = Math.atan2(deltaY, deltaX)

  return {
    faceX: clamp(deltaX / 20, -15, 15),
    faceY: clamp(deltaY / 30, -10, 10),
    pupilX: Math.cos(angle) * distance,
    pupilY: Math.sin(angle) * distance,
    skew: clamp(-deltaX / 120, -6, 6)
  }
}

function updateCharacterMotion(mouseX = lastMouseX, mouseY = lastMouseY): void {
  const nextStyle = createDefaultCharacterStyle()

  authCharacters.forEach((character) => {
    const element = document.querySelector<HTMLElement>(`.${character.className}`)
    if (!element) return

    const motion = calculateCharacterMotion(element, mouseX, mouseY)
    nextStyle[`--${character.id}-face-x`] = `${motion.faceX.toFixed(2)}px`
    nextStyle[`--${character.id}-face-y`] = `${motion.faceY.toFixed(2)}px`
    nextStyle[`--${character.id}-pupil-x`] = `${motion.pupilX.toFixed(2)}px`
    nextStyle[`--${character.id}-pupil-y`] = `${motion.pupilY.toFixed(2)}px`
    nextStyle[`--${character.id}-skew`] = `${motion.skew.toFixed(2)}deg`
  })

  characterStageStyle.value = nextStyle
}

function handleWindowMouseMove(event: MouseEvent): void {
  lastMouseX = event.clientX
  lastMouseY = event.clientY
  updateCharacterMotion(event.clientX, event.clientY)
}

function findPasswordInput(): HTMLInputElement | null {
  return document.querySelector<HTMLInputElement>(
    '.auth-form-panel input#password, .auth-form-panel input[autocomplete="current-password"], .auth-form-panel input[autocomplete="new-password"]'
  )
}

function isAuthFormInput(target: EventTarget | null): target is HTMLInputElement {
  return target instanceof HTMLInputElement && Boolean(target.closest('.auth-form-panel'))
}

function syncPasswordAnimationState(): void {
  const previousShowing = isShowingPassword.value
  const passwordInput = findPasswordInput()
  passwordLength.value = passwordInput?.value.length ?? 0
  passwordVisible.value = passwordInput?.type === 'text'

  if (!previousShowing && isShowingPassword.value) {
    startPeekLoop(true)
  } else if (!isShowingPassword.value) {
    startPeekLoop(false)
  }

  updateCharacterMotion()
}

function triggerLookingAtEachOther(): void {
  isLookingAtEachOther.value = true
  if (lookingTimer) {
    clearTimeout(lookingTimer)
  }
  lookingTimer = setTimeout(() => {
    isLookingAtEachOther.value = false
  }, 800)
}

function handleAuthFocusIn(event: FocusEvent): void {
  if (!isAuthFormInput(event.target)) return

  const passwordInput = findPasswordInput()
  isTyping.value = event.target !== passwordInput
  if (isTyping.value) {
    triggerLookingAtEachOther()
  }
  syncPasswordAnimationState()
}

function handleAuthFocusOut(): void {
  window.setTimeout(() => {
    const activeElement = document.activeElement
    isTyping.value =
      activeElement instanceof HTMLInputElement &&
      Boolean(activeElement.closest('.auth-form-panel')) &&
      activeElement !== findPasswordInput()
  }, 0)
}

function handleAuthInput(event: Event): void {
  if (!isAuthFormInput(event.target)) return

  if (event.target !== findPasswordInput()) {
    triggerLookingAtEachOther()
  }
  syncPasswordAnimationState()
}

function handleAuthClick(): void {
  window.setTimeout(syncPasswordAnimationState, 0)
}

function startPeekLoop(active: boolean): void {
  if (!active) {
    peekLoopActive = false
    isPurplePeeking.value = false
    if (peekTimer) clearTimeout(peekTimer)
    if (peekReleaseTimer) clearTimeout(peekReleaseTimer)
    return
  }

  if (peekLoopActive) return
  peekLoopActive = true
  triggerPurplePeek()
}

function triggerPurplePeek(): void {
  if (!peekLoopActive || !isShowingPassword.value) return

  isPurplePeeking.value = true
  if (peekReleaseTimer) clearTimeout(peekReleaseTimer)
  peekReleaseTimer = setTimeout(() => {
    isPurplePeeking.value = false
  }, 800)

  if (peekTimer) clearTimeout(peekTimer)
  peekTimer = setTimeout(triggerPurplePeek, Math.random() * 3000 + 2000)
}

function scheduleBlink(character: 'purple' | 'black'): void {
  const timer = setTimeout(() => {
    if (character === 'purple') {
      isPurpleBlinking.value = true
      purpleBlinkReleaseTimer = setTimeout(() => {
        isPurpleBlinking.value = false
        scheduleBlink('purple')
      }, 150)
    } else {
      isBlackBlinking.value = true
      blackBlinkReleaseTimer = setTimeout(() => {
        isBlackBlinking.value = false
        scheduleBlink('black')
      }, 150)
    }
  }, Math.random() * 4000 + 3000)

  if (character === 'purple') {
    purpleBlinkTimer = timer
  } else {
    blackBlinkTimer = timer
  }
}

function clearCharacterTimers(): void {
  ;[
    lookingTimer,
    peekTimer,
    peekReleaseTimer,
    purpleBlinkTimer,
    purpleBlinkReleaseTimer,
    blackBlinkTimer,
    blackBlinkReleaseTimer
  ].forEach((timer) => {
    if (timer) clearTimeout(timer)
  })
}

onMounted(() => {
  isDark.value = document.documentElement.classList.contains('dark')
  appStore.fetchPublicSettings()
  window.addEventListener('mousemove', handleWindowMouseMove, { passive: true })
  document.addEventListener('focusin', handleAuthFocusIn)
  document.addEventListener('focusout', handleAuthFocusOut)
  document.addEventListener('input', handleAuthInput)
  document.addEventListener('click', handleAuthClick, true)
  syncPasswordAnimationState()
  scheduleBlink('purple')
  scheduleBlink('black')
})

onBeforeUnmount(() => {
  window.removeEventListener('mousemove', handleWindowMouseMove)
  document.removeEventListener('focusin', handleAuthFocusIn)
  document.removeEventListener('focusout', handleAuthFocusOut)
  document.removeEventListener('input', handleAuthInput)
  document.removeEventListener('click', handleAuthClick, true)
  clearCharacterTimers()
})
</script>

<style scoped>
.auth-shell {
  display: grid;
  height: 100vh;
  height: 100dvh;
  min-height: 100vh;
  min-height: 100dvh;
  background: #ffffff;
  color: #020617;
}

:global(.dark) .auth-shell {
  background: #050b18;
  color: #f8fafc;
}

.auth-brand-panel {
  display: none;
  position: relative;
  height: 100vh;
  height: 100dvh;
  min-height: 100vh;
  min-height: 100dvh;
  overflow: hidden;
  background:
    radial-gradient(circle at 18% 14%, rgba(0, 166, 183, 0.26), transparent 33%),
    radial-gradient(circle at 78% 18%, rgba(37, 99, 235, 0.18), transparent 34%),
    radial-gradient(circle at 40% 46%, rgba(210, 218, 227, 0.2), transparent 50%),
    linear-gradient(180deg, #919ca9 0%, #657386 100%);
  padding: clamp(3rem, 3.2vw, 3.75rem);
  color: white;
}

.auth-brand-panel::before {
  content: '';
  position: absolute;
  inset: 0;
  pointer-events: none;
  background:
    radial-gradient(ellipse at 38% 50%, rgba(203, 210, 219, 0.2), transparent 54%),
    linear-gradient(90deg, rgba(255, 255, 255, 0.05), transparent 42%),
    linear-gradient(180deg, rgba(15, 23, 42, 0), rgba(15, 23, 42, 0.12));
}

.auth-brand-panel::after {
  display: none;
}

.auth-brand-link,
.auth-brand-stage,
.auth-brand-footer {
  position: relative;
  z-index: 1;
}

.auth-brand-link {
  display: inline-flex;
  width: fit-content;
  color: inherit;
}

.auth-brand-mark,
.auth-mobile-logo {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  overflow: hidden;
  border-radius: 8px;
  background: transparent;
}

.auth-brand-mark-compact {
  width: 2.6rem;
  height: 2.6rem;
  background: rgba(255, 255, 255, 0.12);
}

.auth-brand-mark-wide {
  width: min(14rem, 26vw);
  aspect-ratio: 1492 / 377;
}

.auth-logo-image {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.auth-mobile-logo-compact {
  width: 2.25rem;
  height: 2.25rem;
}

.auth-mobile-logo-wide {
  width: 10rem;
  aspect-ratio: 1492 / 377;
}

.auth-brand-stage {
  flex: 1;
  min-height: 0;
  margin-top: clamp(2.25rem, 6vh, 4.5rem);
  padding: 0;
}

.auth-people-stage {
  --core-face-x: 0px;
  --core-face-y: 0px;
  --core-pupil-x: 0px;
  --core-pupil-y: 0px;
  --core-skew: 0deg;
  --route-face-x: 0px;
  --route-face-y: 0px;
  --route-pupil-x: 0px;
  --route-pupil-y: 0px;
  --route-skew: 0deg;
  --model-face-x: 0px;
  --model-face-y: 0px;
  --model-pupil-x: 0px;
  --model-pupil-y: 0px;
  --model-skew: 0deg;
  --meter-face-x: 0px;
  --meter-face-y: 0px;
  --meter-pupil-x: 0px;
  --meter-pupil-y: 0px;
  --meter-skew: 0deg;
  display: block;
  position: relative;
  width: 100%;
  max-width: 48rem;
  margin-inline: auto;
}

.auth-people-aura {
  position: absolute;
  left: 42%;
  bottom: 20%;
  width: min(31rem, 72%);
  aspect-ratio: 1.05;
  transform: translateX(-50%);
  border-radius: 999px;
  background:
    radial-gradient(circle at 44% 42%, rgba(203, 210, 220, 0.42), transparent 46%),
    rgba(77, 88, 102, 0.1);
  filter: blur(28px);
  opacity: 0.78;
}

.auth-people-signal {
  display: none;
}

.auth-people-signal-top {
  bottom: clamp(20rem, 35vh, 28rem);
}

.auth-people-signal-bottom {
  bottom: clamp(6rem, 13vh, 10rem);
}

.auth-people-ground {
  position: absolute;
  left: 8%;
  right: 12%;
  bottom: clamp(3.65rem, 8.3vh, 5.2rem);
  height: 2px;
  border-radius: 999px;
  background: rgba(90, 101, 116, 0.48);
}

.auth-person {
  --lift: 0px;
  --base-skew: 0deg;
  --body-skew: 0deg;
  --mode-skew: 0deg;
  --mode-x: 0px;
  --face-x: 0px;
  --face-y: 0px;
  --face-pose: none;
  --pupil-x: 0px;
  --pupil-y: 0px;
  --active-scale: 1;
  position: absolute;
  bottom: clamp(3.65rem, 8.3vh, 5.2rem);
  z-index: 2;
  display: block;
  border: 0;
  padding: 0;
  cursor: pointer;
  overflow: hidden;
  box-shadow: none;
  transform: skewX(calc(var(--base-skew) + var(--mode-skew) + var(--body-skew))) scale(var(--active-scale));
  transform-origin: 50% 100%;
  translate: var(--mode-x) var(--lift);
  will-change: transform, translate, filter;
  transition:
    height 520ms ease-in-out,
    left 520ms ease-in-out,
    translate 520ms ease-in-out,
    transform 520ms ease-in-out,
    filter 180ms ease;
}

.auth-person::before {
  display: none;
}

.auth-person::after {
  display: none;
}

.auth-person:hover,
.auth-person:focus-visible,
.auth-person.is-active {
  --lift: -16px;
  --active-scale: 1.018;
  filter: saturate(1.07) brightness(1.04);
}

.auth-person:active {
  --lift: -7px;
  --active-scale: 0.99;
}

.auth-person:focus-visible {
  outline: 3px solid rgba(255, 255, 255, 0.82);
  outline-offset: 5px;
}

.auth-person-shine {
  display: none;
}

.auth-person-face {
  position: absolute;
  left: 50%;
  top: 12%;
  z-index: 1;
  display: grid;
  justify-items: center;
  gap: clamp(1.25rem, 2.2vw, 1.8rem);
  transform: translate(calc(-50% + var(--face-x)), var(--face-y)) var(--face-pose);
  transition: transform 160ms ease-out;
}

.auth-person-eyes {
  display: flex;
  gap: clamp(1.35rem, 2.2vw, 1.8rem);
}

.auth-person-eye {
  position: relative;
  display: block;
  width: clamp(1rem, 1.3vw, 1.18rem);
  height: clamp(1rem, 1.3vw, 1.18rem);
  border-radius: 999px;
  background: #f8fafc;
  box-shadow: none;
}

.auth-person-core .auth-person-eye,
.auth-person-meter .auth-person-eye {
  transform: translate(var(--pupil-x), var(--pupil-y));
  transition: transform 80ms linear;
}

.auth-person-eye::after {
  content: '';
  position: absolute;
  left: 50%;
  top: 50%;
  width: 42%;
  height: 42%;
  border-radius: 999px;
  background: #242424;
  transform: translate(calc(-50% + var(--pupil-x)), calc(-50% + var(--pupil-y)));
  transition: transform 80ms linear;
}

.auth-person-mouth {
  display: block;
  width: clamp(2.4rem, 4.6vw, 3.55rem);
  height: 0;
  border-bottom: 4px solid #303030;
  border-radius: 999px;
  transform: none;
}

.auth-person-core {
  --body-skew: var(--core-skew);
  --face-x: var(--core-face-x);
  --face-y: var(--core-face-y);
  --pupil-x: var(--core-pupil-x);
  --pupil-y: var(--core-pupil-y);
  left: 5.2%;
  z-index: 5;
  width: clamp(14rem, 17.4vw, 19.4rem);
  height: clamp(13rem, 26vh, 17rem);
  border-radius: 999px 999px 2px 2px;
  background: #ff9664;
}

.auth-person-core .auth-person-face {
  top: 38%;
}

.auth-person-route {
  --base-skew: -6deg;
  --body-skew: var(--route-skew);
  --face-x: var(--route-face-x);
  --face-y: var(--route-face-y);
  --face-pose: skewX(6deg);
  --pupil-x: var(--route-pupil-x);
  --pupil-y: var(--route-pupil-y);
  left: 24.5%;
  z-index: 2;
  width: clamp(10rem, 12vw, 14.1rem);
  height: clamp(25rem, 52vh, 33rem);
  border-radius: 8px;
  background: #6d3df4;
}

.auth-person-route .auth-person-face {
  top: 12%;
}

.auth-person-model {
  --body-skew: var(--model-skew);
  --face-x: var(--model-face-x);
  --face-y: var(--model-face-y);
  --pupil-x: var(--model-pupil-x);
  --pupil-y: var(--model-pupil-y);
  left: 46.5%;
  z-index: 4;
  width: clamp(7.8rem, 8.2vw, 9.8rem);
  height: clamp(19rem, 40vh, 25rem);
  border-radius: 8px;
  background: #292929;
}

.auth-person-model .auth-person-face {
  top: 8%;
}

.auth-person-meter {
  --body-skew: var(--meter-skew);
  --face-x: var(--meter-face-x);
  --face-y: var(--meter-face-y);
  --pupil-x: var(--meter-pupil-x);
  --pupil-y: var(--meter-pupil-y);
  left: 55.8%;
  z-index: 6;
  width: clamp(8.8rem, 10.2vw, 12rem);
  height: clamp(15rem, 30vh, 19rem);
  border-radius: 999px 999px 2px 2px;
  background: #eadb49;
}

.auth-person-meter .auth-person-face {
  top: 11%;
  gap: clamp(2rem, 4vh, 2.8rem);
}

.auth-person-core .auth-person-mouth,
.auth-person-route .auth-person-mouth,
.auth-person-model .auth-person-mouth {
  display: none;
}

.auth-person-core .auth-person-eye::after,
.auth-person-meter .auth-person-eye::after {
  display: none;
}

.auth-person-core .auth-person-eye,
.auth-person-meter .auth-person-eye {
  width: clamp(0.7rem, 1vw, 0.88rem);
  height: clamp(0.7rem, 1vw, 0.88rem);
  background: #282828;
}

.is-typing .auth-person-route,
.is-hiding-password .auth-person-route {
  --mode-skew: -12deg;
  --mode-x: clamp(1.85rem, 3.4vw, 2.5rem);
  height: clamp(27rem, 57vh, 36rem);
}

.is-hiding-password .auth-person-model {
  --mode-skew: 3deg;
}

.is-looking-at-each-other .auth-person-route {
  --route-pupil-x: 3px;
  --route-pupil-y: 4px;
}

.is-looking-at-each-other .auth-person-route .auth-person-face {
  left: 42%;
  top: 16%;
}

.is-looking-at-each-other .auth-person-model {
  --model-pupil-x: 0px;
  --model-pupil-y: -4px;
  --mode-skew: 10deg;
  --mode-x: clamp(0.8rem, 1.8vw, 1.25rem);
}

.is-looking-at-each-other .auth-person-model .auth-person-face {
  left: 46%;
  top: 5%;
}

.is-showing-password .auth-person {
  --body-skew: 0deg;
  --mode-skew: 0deg;
  --mode-x: 0px;
}

.is-showing-password .auth-person-face {
  transition-duration: 520ms;
  transition-timing-function: ease-in-out;
}

.is-showing-password .auth-person-route {
  --base-skew: 0deg;
  --route-pupil-x: -4px;
  --route-pupil-y: -4px;
}

.is-showing-password.is-purple-peeking .auth-person-route {
  --route-pupil-x: 4px;
  --route-pupil-y: 5px;
}

.is-showing-password .auth-person-route .auth-person-face {
  left: 22%;
  top: 9%;
  transform: none;
}

.is-showing-password .auth-person-model {
  --model-pupil-x: -4px;
  --model-pupil-y: -4px;
}

.is-showing-password .auth-person-model .auth-person-face {
  left: 34%;
  top: 9%;
  transform: none;
}

.is-showing-password .auth-person-core {
  --core-pupil-x: -5px;
  --core-pupil-y: -4px;
}

.is-showing-password .auth-person-core .auth-person-face {
  left: 23%;
  top: 43%;
  transform: none;
}

.is-showing-password .auth-person-meter {
  --meter-pupil-x: -5px;
  --meter-pupil-y: -4px;
}

.is-showing-password .auth-person-meter .auth-person-face {
  left: 25%;
  top: 15%;
  transform: none;
}

.is-showing-password .auth-person-meter .auth-person-mouth {
  width: clamp(3rem, 4.2vw, 4.25rem);
}

.is-purple-blinking .auth-person-route .auth-person-eye,
.is-black-blinking .auth-person-model .auth-person-eye {
  height: 2px;
  transform: translateY(0.45rem);
  overflow: hidden;
}

.is-purple-blinking .auth-person-route .auth-person-eye::after,
.is-black-blinking .auth-person-model .auth-person-eye::after {
  display: none;
}

.auth-brand-footer {
  display: flex;
  align-items: center;
  justify-content: flex-start;
  gap: 2.5rem;
  color: rgba(43, 54, 68, 0.46);
  font-size: 0.88rem;
  font-weight: 500;
  letter-spacing: 0;
  text-transform: none;
}

.auth-brand-footer a {
  color: inherit;
  text-decoration: none;
  transition: color 150ms ease;
}

.auth-brand-footer a:hover,
.auth-brand-footer a:focus-visible {
  color: rgba(15, 23, 42, 0.66);
}

@media (prefers-reduced-motion: reduce) {
  .auth-person {
    transition: none;
  }

  .auth-person-face,
  .auth-person-eye,
  .auth-person-eye::after {
    transition: none;
  }
}

.auth-mobile-brand {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  margin-bottom: 2rem;
}

.auth-form-panel {
  display: flex;
  height: 100vh;
  height: 100dvh;
  min-height: 100vh;
  min-height: 100dvh;
  min-width: 0;
  overflow-y: auto;
  background:
    linear-gradient(rgba(15, 23, 42, 0.025) 1px, transparent 1px),
    linear-gradient(90deg, rgba(15, 23, 42, 0.025) 1px, transparent 1px),
    #ffffff;
  background-size: 60px 60px;
}

:global(.dark) .auth-form-panel {
  background:
    linear-gradient(rgba(148, 163, 184, 0.04) 1px, transparent 1px),
    linear-gradient(90deg, rgba(148, 163, 184, 0.04) 1px, transparent 1px),
    #050b18;
  background-size: 60px 60px;
}

.auth-form-inner {
  width: min(100%, 29rem);
  margin: auto;
  padding: clamp(1.5rem, 5vw, 3rem) 1.25rem;
}

.auth-card {
  width: 100%;
  margin: 0 auto;
  border: 0;
  border-radius: 0;
  background: transparent;
  padding: 0;
  box-shadow: none;
}

:global(.dark) .auth-card {
  background: transparent;
}

.auth-card :deep(h2) {
  color: #020617;
  font-size: clamp(2rem, 4vw, 2.45rem);
  font-weight: 800;
  letter-spacing: 0;
  line-height: 1.08;
}

:global(.dark) .auth-card :deep(h2) {
  color: #f8fafc;
}

.auth-card :deep(.input-label) {
  margin-bottom: 0.65rem;
  color: #0f172a;
  font-size: 0.9rem;
  font-weight: 700;
}

:global(.dark) .auth-card :deep(.input-label) {
  color: #e2e8f0;
}

.auth-card :deep(.input) {
  min-height: 3.5rem;
  border-color: #dbe3ef;
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.92);
  color: #020617;
  font-size: 0.96rem;
  box-shadow: 0 1px 0 rgba(15, 23, 42, 0.03);
}

.auth-card :deep(.input:focus) {
  border-color: #00a6b7;
  box-shadow: 0 0 0 4px rgba(0, 166, 183, 0.13);
}

:global(.dark) .auth-card :deep(.input) {
  border-color: rgba(148, 163, 184, 0.24);
  background: rgba(15, 23, 42, 0.76);
  color: #f8fafc;
}

.auth-card :deep(.btn) {
  min-height: 3.5rem;
  border-radius: 999px;
  font-size: 0.96rem;
}

.auth-card :deep(.btn-primary) {
  border: 0;
  background: linear-gradient(135deg, #008b99, #00a6b7);
  color: #ffffff;
  box-shadow: 0 14px 28px rgba(0, 139, 153, 0.22);
}

.auth-card :deep(.btn-primary:hover) {
  background: linear-gradient(135deg, #0e7490, #008b99);
}

.auth-card :deep(.btn-secondary) {
  border-color: #dbe3ef;
  background: rgba(255, 255, 255, 0.92);
  color: #0f172a;
}

:global(.dark) .auth-card :deep(.btn-secondary) {
  border-color: rgba(148, 163, 184, 0.24);
  background: rgba(15, 23, 42, 0.76);
  color: #f8fafc;
}

@media (min-width: 1024px) {
  .auth-shell {
    grid-template-columns: minmax(34rem, 50vw) minmax(0, 1fr);
  }

  .auth-brand-panel {
    display: flex;
    flex-direction: column;
  }

  .auth-mobile-brand {
    display: none;
  }
}

@media (max-width: 1220px) {
  .auth-brand-panel {
    padding: 2.5rem;
  }

  .auth-person-core {
    left: 3%;
  }

  .auth-person-route {
    left: 22%;
  }

  .auth-person-model {
    left: 43%;
  }

  .auth-person-meter {
    left: 52%;
  }
}

@media (max-width: 520px) {
  .auth-form-inner {
    width: 100%;
    padding: 1.5rem;
  }

  .auth-card :deep(h2) {
    font-size: 1.8rem;
  }

  .auth-card :deep(.btn),
  .auth-card :deep(.input) {
    min-height: 3.25rem;
  }
}
</style>
