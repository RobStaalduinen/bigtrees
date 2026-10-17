<template>
  <page-template>
    <app-header title='Schedule'>
      <template v-slot:header-left>
        <h1 class="page-title">Schedule</h1>
      </template>
    </app-header>
    <app-scheduled-items></app-scheduled-items>
  </page-template>
</template>

<script>
  import ScheduledItems from '../components/estimates/scheduled_items.vue';

  export default {
    components: {
      'app-scheduled-items': ScheduledItems
    }
  }
</script>

<style scoped>
.page-title {
  margin: 0;
  font-size: 21px;
  font-weight: 700;
  letter-spacing: -0.01em;
}

@media(min-width: 760px) {
  .page-title {
    font-size: 24px;
  }
}
</style>
