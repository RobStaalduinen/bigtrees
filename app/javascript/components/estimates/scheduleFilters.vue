<template>
  <app-right-sidebar
    :id="id"
    title="Filters"
    submitText="Done"
    :onSubmit="close"
    hideCancel
  >
    <template v-slot:content>
      <div class="filter-rows">
        <div class="filter-row">
          <span class="filter-label">Sort by</span>
          <b-form-select class="filter-select" :value="sortBy" :options="sortOptions" @change="v => selectOption('sortBy', v)" />
        </div>

        <div class="filter-row filter-row--top">
          <span class="filter-label">Tags</span>
          <!-- The selector only reads its value on mount, so remount it when
               the tags are changed from outside (e.g. a filter reset). -->
          <app-tag-selector
            id="schedule-tag-selector"
            :key="tagSelectorKey"
            :value="tagIds"
            @input="v => selectOption('tagIds', v)"
          />
        </div>
      </div>
    </template>
  </app-right-sidebar>
</template>

<script>
import TagSelector from '@/components/tags/views/selector.vue'

// Trimmed-down sibling of ./filters.vue for the Schedule page: only sort
// order and tags matter there.
export default {
  components: {
    'app-tag-selector': TagSelector
  },
  props: {
    id: {
      required: true,
      type: String
    },
    value: {
      type: Object,
      default: function() {
        return { sortBy: 'schedule', tagIds: [] }
      }
    }
  },
  data() {
    return {
      sortOptions: [
        { value: 'schedule', text: 'Scheduled (nearest first)' },
        { value: 'date', text: 'Date (newest first)' },
        { value: 'priority', text: 'Priority (highest first)' },
        { value: 'difficulty_high', text: 'Difficulty (highest first)' },
        { value: 'difficulty_low', text: 'Difficulty (lowest first)' }
      ],
      sortBy: this.value.sortBy || 'schedule',
      tagIds: this.value.tagIds || [],
      tagSelectorKey: 0
    }
  },
  methods: {
    close() {
      this.$root.$emit('bv::toggle::collapse', this.id);
    },
    selectOption(key, value) {
      this[key] = value;
      this.$emit('input', { sortBy: this.sortBy, tagIds: this.tagIds });
    }
  },
  watch: {
    value() {
      this.sortBy = this.value.sortBy || 'schedule';

      const incoming = this.value.tagIds || [];
      if (incoming.join(',') !== this.tagIds.join(',')) {
        this.tagIds = incoming;
        this.tagSelectorKey += 1;
      }
    }
  }
}
</script>

<style scoped>
  .filter-rows {
    margin-top: 4px;
  }

  .filter-row {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
    padding: 10px 0;
    border-bottom: 1px solid #f0f0f0;
  }

  .filter-row:last-child {
    border-bottom: none;
  }

  .filter-row--top {
    align-items: flex-start;
  }

  .filter-label {
    font-size: 13px;
    font-weight: 600;
    color: #444;
    flex: 0 0 auto;
    min-width: 74px;
  }

  .filter-row--top .filter-label {
    padding-top: 4px;
  }

  .filter-select {
    flex: 1 1 auto;
    max-width: 240px;
  }
</style>
