<template>
  <div class="row">{{ label }}</div>
</template>
<script setup lang="ts">
const label = `Items: ${props.count}`
</script>
