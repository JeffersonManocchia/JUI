<template>
  <view class="jui-COMPONENT-root">
    <!-- Internal nodes: add flatten where eligible. Text styles go on <text>. -->
  </view>
</template>

<script setup lang="uts">
import { useJuiConfig } from '../../composables/use-jui-config'

defineOptions({
  styleIsolation: 'isolated',
  externalClasses: ['jui-COMPONENT-body']
})

const props = withDefaults(defineProps<{
  // semantic props only; no color/fontSize/radius/margin props
}>(), {
})

const emit = defineEmits<{
  (e: 'change', value: string): void
}>()

const config = useJuiConfig()

function doSomething(): void {
  emit('change', '')
}

defineExpose({
  doSomething
})
</script>

<style>
.jui-COMPONENT-root {
  color: var(--jui-color-text, #1F2430);
  font-size: var(--jui-font-size-md, 14px);
  border-radius: var(--jui-radius-lg, 12px);
}
</style>
