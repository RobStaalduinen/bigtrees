/* eslint no-console:0 */
// This file is automatically compiled by Webpack, along with any other files
// present in this directory. You're encouraged to place your actual application logic in
// a relevant structure within app/javascript and only use these pack files to reference
// that code so it'll be compiled.
//
// To reference this file, add <%= javascript_pack_tag 'application' %> to the appropriate
// layout file, like app/views/layouts/application.html.erb


// Uncomment to copy all static images under ../images to the output folder and reference
// them with the image_pack_tag helper in views (e.g <%= image_pack_tag 'rails.png' %>)
// or the `imagePath` JavaScript helper below.
//
// const images = require.context('../images', true)
// const imagePath = (name) => images(name, true)

import Vue from 'vue'
import { BootstrapVue, IconsPlugin } from 'bootstrap-vue'
import VueRouter from 'vue-router';
import { ValidationProvider, ValidationObserver } from 'vee-validate';
import { extend } from 'vee-validate';
import { required, email } from 'vee-validate/dist/rules';
import Editor from 'vue-image-markup';

import "../stylesheets/custom_theme.scss";


Vue.component('ValidationProvider', ValidationProvider);
Vue.component('ValidationObserver', ValidationObserver);
Vue.component('Editor', Editor);

extend('required', {
  ...required,
  message: 'This field is required'
});

extend('email', {
  ...email,
  message: 'Please enter a valid email address'
});


Vue.use(BootstrapVue)
Vue.use(IconsPlugin)
Vue.use(VueRouter);
Vue.use(require('vue-moment'));

import App from '../app.vue'
// Bootstrap + Bootstrap-Vue and all app global styles are imported via
// stylesheets/custom_theme.scss (at the top of this file) so the cascade
// order is deterministic. Only the third-party multiselect CSS is separate.
import "vue-multiselect/dist/vue-multiselect.min.css"

import moment from 'moment'

import Multiselect from 'vue-multiselect';
import { ToggleButton } from 'vue-js-toggle-button';

Vue.component('multiselect', Multiselect)
Vue.component('toggle-button', ToggleButton)

// Global components
import Header from '../components/ui/header.vue'
import ShadowBox from '../components/ui/shadowBox.vue'
import Loader from '../components/ui/loader.vue';
import LoadingOverlay from '../components/ui/loadingOverlay.vue';
import AppButton from '../components/ui/button.vue';
import PageTemplate from '../components/templates/pageTemplate.vue';
import Collapsable from '../components/ui/collapsable.vue';
import CollapsableListItem from '../components/ui/collapsableListItem.vue';
import CollapsableActionBar from '../components/ui/collapsableActionBar.vue';
import ActionBarItem from '../components/ui/actionBarItem.vue';
import RightSidebar from '../components/ui/rightSidebar.vue';
import RightSidebarForm from '../components/ui/rightSidebarForm.vue';
import ScrollableRightSidebar from '../components/ui/scrollableRightSidebar.vue';
import Tag from '../components/ui/tag.vue'
import ColourPicker from '../components/ui/colourPicker.vue';
import UpdateBanner from '../components/ui/updateBanner.vue';
import Pill from '../components/ui/pill.vue';
import SegmentedControl from '../components/ui/segmentedControl.vue';
import Uploader from '../components/file/uploader.vue';

Vue.component('app-header', Header)
Vue.component('app-shadow-box', ShadowBox)
Vue.component('app-loader', Loader)
Vue.component('app-loading-overlay', LoadingOverlay)
Vue.component('page-template', PageTemplate)
Vue.component('app-button', AppButton)
Vue.component('app-collapsable', Collapsable)
Vue.component('app-collapsable-list-item', CollapsableListItem)
Vue.component('app-collapsable-action-bar', CollapsableActionBar)
Vue.component('app-action-bar-item', ActionBarItem)
Vue.component('app-right-sidebar', RightSidebar)
Vue.component('app-right-sidebar-form', RightSidebarForm)
Vue.component('app-scrollable-sidebar', ScrollableRightSidebar)
Vue.component('app-tag', Tag);
Vue.component('app-colour-picker', ColourPicker);
Vue.component('app-update-banner', UpdateBanner);
Vue.component('app-pill', Pill);
Vue.component('app-segmented-control', SegmentedControl);
Vue.component('app-uploader', Uploader);


// Form components
import SearchField from '../components/form/searchField.vue';
import Pagination from '../components/form/pagination.vue';
import ArrowPagination from '../components/form/arrowPagination.vue';
import InputField from '../components/form/inputField.vue';
import TextArea from '../components/form/textArea.vue';
import NumberField from '../components/form/numberField.vue';
import SelectField from '../components/form/selectField';
import DatePicker from '../components/form/datePicker.vue';
import RichText from '../components/form/richText.vue';
import TimePicker from '../components/form/timePicker.vue';
import SubmitButton from '../components/form/submitButton.vue';
import Multi from '../components/form/multiSelect.vue';
import CheckboxHighlight from '../components/form/checkboxHighlight.vue';
import CheckboxRightLabel from '../components/form/checkboxRightLabel.vue';
import EmailContent from '../components/form/emailContent.vue';
import ConditionalBox from '../components/form/conditionalBox.vue';

Vue.component('app-search-field', SearchField);
Vue.component('app-pagination', Pagination);
Vue.component('app-arrow-pagination', ArrowPagination);
Vue.component('app-input-field', InputField);
Vue.component('app-text-area', TextArea)
Vue.component('app-number-field', NumberField);
Vue.component('app-select-field', SelectField);
Vue.component('app-submit-button', SubmitButton);
Vue.component('app-multi-select', Multi);
Vue.component('app-checkbox-highlight', CheckboxHighlight);
Vue.component('app-datepicker', DatePicker);
Vue.component('app-rich-text', RichText);
Vue.component('app-timepicker', TimePicker);
Vue.component('app-checkbox-right-label', CheckboxRightLabel);
Vue.component('app-email-content', EmailContent);
Vue.component('app-conditional-box', ConditionalBox);

//Mixins
import AxiosMixin from '../mixins/axiosMixin';
import PermissionMixin from '../mixins/permissionMixin';
Vue.mixin(AxiosMixin)
Vue.mixin(PermissionMixin)

// Filters

Vue.filter('localizeTimepicker', function (value) {
  if (!value) return ''
  var time = moment(value, 'HH:mm:ss');
  return time.format("h:mm a");
})

Vue.filter('currency', function (value) {
  if (typeof value !== "number") {
      return value;
  }
  var formatter = new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency: 'USD',
      minimumFractionDigits: 2
  });
  return formatter.format(value);
});

Vue.filter('localizeDate', function(date) {
  return moment(date).format('MMMM Do, YYYY');
})

// Collapses a single-day range (or a missing end date) to just the start date.
// Pass 'short' for abbreviated months (Oct vs October) where space is tight.
Vue.filter('localizeDateRange', function(startDate, endDate, style) {
  const format = style === 'short' ? 'MMM Do, YYYY' : 'MMMM Do, YYYY';
  const start = moment(startDate).format(format);
  if (!endDate || moment(endDate).isSame(startDate, 'day')) {
    return start;
  }
  return `${start} - ${moment(endDate).format(format)}`;
})

Vue.filter('localizeDateTime', function(date) {
  return moment(date).format('MMMM Do, YYYY h:mm a');
})

Vue.filter('shortDate', function(date) {
  return moment(date).format('D MMM YYYY');
})

// Pages
import Hours from '../pages/hours.vue'
import Customers from '../pages/customers.vue'
import Estimates from '../pages/estimates.vue'
import CreateEstimate from '../pages/createEstimate.vue'
import SingleEstimate from '../pages/singleEstimate.vue'
import Users from '../pages/users.vue';
import Equipment from '../pages/equipment.vue';
import Receipts from '../pages/receipts.vue';
import Vehicles from '../pages/vehicles.vue'
import Employees from '../pages/employees.vue';
import Company from '../pages/company.vue';
import Organizations from '../pages/organizations.vue';
import Schedule from '../pages/schedule.vue';
import EmailTemplate from '../pages/emailTemplate.vue';

import { store } from '../store/store.js';

// Durable, global background upload queue. Hydrates persisted jobs and resumes
// any non-terminal work once per session; exposed to components as $uploads.
import { initUploadManager } from '../services/upload/uploadManager.js';
const uploadManager = initUploadManager();
Vue.prototype.$uploads = uploadManager;

const routes = [
  { path: '/admin/hours', component: Hours, name: 'hours' },
  { path: '/admin/customers', component: Customers },
  {
    path: '/admin/estimates',
    component: Estimates,
    meta: {
      authRequired: true,
      permission: { page: 'estimates', permission_type: 'update' }
    }
  },
  {
    path: '/admin/schedule',
    component: Schedule,
    meta: {
      authRequired: true,
      permission: { page: 'estimates', permission_type: 'list' }
    }
  },
  {
    path: '/admin/receipts',
    component: Receipts ,
    meta: {
      authRequired: true,
      permission: { page: 'receipts', permission_type: 'list' }
    }
  },
  {
    path: '/admin/vehicles',
    component: Vehicles,
    meta: {
      authRequired: true,
      permission: { page: 'receipts', permission_type: 'list' }
    }
  },
  {
    path: '/admin/employees',
    component: Employees,
    meta: {
      authRequired: true,
      permission: { page: 'arborists', permission_type: 'list' }
    }
  },
  { path: '/admin/estimates/new', component: CreateEstimate },
  { path: '/admin/estimates/:estimate_id', component: SingleEstimate },
  { path: '/admin/users/:user_id', component: Users, name: 'profile' },
  { path: '/admin/equipment', component: Equipment },
  {
    path: '/admin/company',
    component: Company,
    meta: {
      authRequired: true,
      permission: { page: 'organizations', permission_type: 'admin' }
    }
  },
  {
    path: '/admin/organizations',
    component: Organizations
  },
  {
    path: '/admin/email_templates/new',
    component: EmailTemplate,
    meta: {
      authRequired: true,
      permission: { page: 'organizations', permission_type: 'admin' }
    }
  },
  {
    path: '/admin/email_templates/:key',
    component: EmailTemplate,
    meta: {
      authRequired: true,
      permission: { page: 'organizations', permission_type: 'admin' }
    }
  }

]


const router = new VueRouter({
  mode: 'history',
  routes: routes
})

router.beforeEach(async (to, from, next) => {
  if(!store.state.user.logged_in) {
    await store.dispatch('authenticate');

    // Still not authenticated, redirect to login
    if(!store.state.user.logged_in) {
      window.location.href = '/login'
    }
  }

  store.state.lastRoute = from.path;
  
  if (to.meta.authRequired) {
    var authRequirement = to.meta.permission;
    if(store.getters.hasPermission(authRequirement.page, authRequirement.permission_type)){
      next();
    }
    else{
      next({ name: 'hours' })
    }
  }
  else {
    next();
  }

})

document.addEventListener('DOMContentLoaded', () => {
  const app = new Vue({
    el: '#app',
    router: router,
    render: h => h(App),
    store: store
  })
})
