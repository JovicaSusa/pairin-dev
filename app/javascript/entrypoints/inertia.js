import { createInertiaApp, router } from '@inertiajs/react'
import { createElement } from 'react'
import { createRoot } from 'react-dom/client'
import AppLayout from '@/layouts/AppLayout'

// Funnel events queued by the server (AnalyticsEvents), sent once each.
// window.posthog isn't there for under-18s or in development.
const sentAnalyticsEvents = new Set()
function sendAnalyticsEvents(page) {
  for (const event of page?.props?.analyticsEvents || []) {
    if (sentAnalyticsEvents.has(event.id)) continue
    sentAnalyticsEvents.add(event.id)
    if (event.user_id) window.posthog?.identify(event.user_id)
    window.posthog?.capture(event.name, event.properties)
  }
}
router.on('navigate', (event) => sendAnalyticsEvents(event.detail.page))

createInertiaApp({
  // Set default page title
  // see https://inertia-rails.dev/guide/title-and-meta
  //
  // title: title => title ? `${title} - App` : 'App',

  // Disable progress bar
  //
  // see https://inertia-rails.dev/guide/progress-indicators
  // progress: false,

  resolve: (name) => {
    const pages = import.meta.glob('../pages/**/*.jsx', {
      eager: true,
    })
    const page = pages[`../pages/${name}.jsx`]
    if (!page) {
      console.error(`Missing Inertia page component: '${name}.jsx'`)
    }

    page.default.layout ||= (page) => createElement(AppLayout, null, page)

    return page
  },

  setup({ el, App, props }) {
    if (el) {
      sendAnalyticsEvents(props.initialPage)
      createRoot(el).render(createElement(App, props))
    } else {
      console.error(
        'Missing root element.\n\n' +
          'If you see this error, it probably means you load Inertia.js on non-Inertia pages.\n' +
          'Consider moving <%= vite_javascript_tag "inertia" %> to the Inertia-specific layout instead.',
      )
    }
  },
})
