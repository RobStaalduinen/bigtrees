<template>
  <div>
    <div id='schedule-controls'>
      <app-button variant='subtle' icon='arrow-counterclockwise' :click='resetFiltering' label='Reset filters'></app-button>
      <app-button variant='outline' icon='funnel' text='Filters' :click='openFilters'></app-button>
    </div>

    <div id='estimates-container'>
      <app-scheduled-item v-for='estimate in estimates' :key='estimate.id' :estimate='estimate'></app-scheduled-item>
      <div v-if='!loading && !error && estimates.length == 0' class='empty-state'>No scheduled work.</div>
      <div v-if='error'>Something bad happened</div>
      <app-loading-overlay v-if='loading'></app-loading-overlay>
    </div>

    <app-schedule-filters id='schedule-filters' v-model='filters'></app-schedule-filters>
  </div>
</template>

<script>
  import ScheduledItem from './scheduled_item.vue';
  import ScheduleFilters from './scheduleFilters.vue';

  const STORAGE_KEY = 'scheduleFilters';
  const defaultFilters = () => ({ sortBy: 'schedule', tagIds: [] });

  export default {
    components: {
      'app-scheduled-item': ScheduledItem,
      'app-schedule-filters': ScheduleFilters
    },
    data() {
      return {
        estimates: [],
        loading: false,
        error: false,
        filters: this.loadFiltering()
      }
    },
    methods: {
      retrieveEstimates() {
        var params = {
          page: 1,
          per_page: 200,
          created_after: 'one_year',
          status: 'scheduled',
          sort_by: this.filters.sortBy,
          tag_ids: this.filters.tagIds
        }

        this.loading = true;
        this.error = false;
        this.axiosGet(`/estimates.json`, params)
          .then(response => {
            this.estimates = response.data.estimates;
            this.loading = false;
          }).catch(() => {
            this.loading = false;
            this.error = true;
          })
      },
      openFilters() {
        this.$root.$emit('bv::toggle::collapse', 'schedule-filters');
      },
      resetFiltering() {
        this.filters = defaultFilters();
      },
      loadFiltering() {
        try {
          return { ...defaultFilters(), ...JSON.parse(localStorage.getItem(STORAGE_KEY)) };
        } catch (e) {
          return defaultFilters();
        }
      }
    },
    mounted() {
      this.retrieveEstimates();
    },
    watch: {
      filters() {
        localStorage.setItem(STORAGE_KEY, JSON.stringify(this.filters));
        this.retrieveEstimates();
      }
    }
  }
</script>

<style scoped>
  #schedule-controls {
    display: flex;
    justify-content: flex-end;
    align-items: center;
    gap: 8px;
    margin-bottom: 8px;
  }

  #estimates-container {
    position: relative;
    min-height: 120px;
    padding-bottom: 64px;
  }

  .empty-state {
    padding: 24px 0;
    text-align: center;
    color: #999;
  }
</style>
