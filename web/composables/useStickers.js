export const useStickers = () => {
  const stickerList = [
    { id: 'eye', name: 'Eye', animation: '/animations/bird.json' },
    { id: 'heart', name: 'Heart', animation: '/animations/inlove.json' },
    { id: 'love', name: 'Love', animation: '/animations/hungry.json' },
    { id: 'star', name: 'Star', animation: '/animations/error.json' },
    { id: 'fire', name: 'Fire', animation: '/animations/ai.json' },
    { id: 'party', name: 'Party', animation: '/animations/cute.json' },
    { id: 'fire2', name: 'Money', animation: '/animations/money.json' },
    { id: 'party2', name: 'Successful', animation: '/animations/successful.json' },
    { id: 'fire3', name: 'Travel', animation: '/animations/travel.json' },
    { id: 'party3', name: 'Wow', animation: '/animations/wow2.json' },
    { id: 'fire4', name: 'Delivery', animation: '/animations/delevery.json' },
    { id: 'party4', name: 'Gift', animation: '/animations/gift.json' },
  ]

  function getStickerById(id) {
    return stickerList.find(s => s.id === id)
  }

  return { stickerList, getStickerById }
}