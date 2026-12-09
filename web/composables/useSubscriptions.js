export function useSubscriptions() {
  const subscribedIds = useState('subscribedCourseIds', () => new Set())

  function subscribe(id) {
    subscribedIds.value.add(String(id))
    subscribedIds.value = new Set(subscribedIds.value)
  }
  function isSubscribed(id) {
    return subscribedIds.value.has(String(id))
  }

  return { subscribe, isSubscribed }
}