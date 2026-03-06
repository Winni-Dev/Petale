// // import { CartItem } from '../types'

// // interface OrderFormData {
// //   name: string
// //   phone: string
// //   deliveryAddress: string
// // }

// // export const useWhatsAppOrder = () => {
// //   const openWhatsAppOrder = (
// //     items: CartItem[], 
// //     total: number, 
// //     formData?: OrderFormData
// //   ) => {
// //     const phoneNumber = '+2250701781701'
    
// //     // Formatage professionnel du message
// //     let message = '🌟 *NOUVELLE COMMANDE*\n\n'
    
// //     // Informations client
// //     if (formData) {
// //       message += '👤 *INFORMATIONS CLIENT*\n'
// //       message += `📝 Nom: ${formData.name}\n`
// //       message += `📱 Téléphone: ${formData.phone}\n`
// //       message += `📍 Lieu de livraison: ${formData.deliveryAddress}\n\n`
// //     }
    
// //     // Détails de la commande
// //     message += '🛍️ *DÉTAILS DE LA COMMANDE*\n'
// //     message += '━━━━━━━━━━━━━━━━━━━━\n'
    
// //     items.forEach((item, index) => {
// //       const itemTotal = item.price * item.quantity
// //       message += `${index + 1}. ${item.quantity}x ${item.name}\n`
// //       message += `   💰 ${item.price.toLocaleString()} FCFA × ${item.quantity} = ${itemTotal.toLocaleString()} FCFA\n\n`
// //     })
    
// //     message += '━━━━━━━━━━━━━━━━━━━━\n'
// //     message += `💰 *TOTAL: ${total.toLocaleString()} FCFA*\n\n`
    
// //     // Message de fin
// //     message += '✅ Merci de confirmer cette commande.\n'
// //     message += '📦 La livraison se fera à l\'adresse indiquée.\n'
// //     message += '💳 Paiement à la livraison.'
    
// //     const encodedText = encodeURIComponent(message)
// //     window.open(`https://wa.me/${phoneNumber}?text=${encodedText}`, '_blank')
// //   }

// //   return { openWhatsAppOrder }
// // }



// // hooks/useWhatsAppOrder.ts
// import { CartItem } from '../types'

// interface OrderFormData {
//   name: string
//   phone: string
//   deliveryAddress: string
// }

// interface PromoInfo {
//   code: string
//   discount_percent: number
// }

// export const useWhatsAppOrder = () => {
//   const formatOrderMessage = (
//     items: CartItem[],
//     totalFinal: number,
//     formData?: OrderFormData,
//     promoInfo?: PromoInfo
//   ): string => {
//     const totalInitial = items.reduce((sum, i) => sum + i.price * i.quantity, 0)
//     let message = '🌟 *NOUVELLE COMMANDE*\n\n'

//     if (formData) {
//       const name = String(formData.name ?? '').trim()
//       const phone = String(formData.phone ?? '').trim()
//       const location = String(formData.deliveryAddress ?? '').trim()
//       // message += '👤 *INFORMATIONS CLIENT*\n'
//       message += `📝 Nom: ${name || '-'}\n`
//       message += `📱 Téléphone: ${phone || '-'}\n`
//       message += `📍 Lieu de livraison: ${location || '-'}\n\n`
//     }

//     // message += '🛍️ *DÉTAILS DE LA COMMANDE*\n'
//     message += '━━━━━━━━━━━━━━━━━━━━\n'

//     items.forEach((item, index) => {
//       const itemTotal = item.price * item.quantity
//       message += `${index + 1}. ${item.quantity}x ${item.name}\n`
//       message += `   💰 ${item.price.toLocaleString()} FCFA × ${item.quantity} = ${itemTotal.toLocaleString()} FCFA\n\n`
//     })

//     message += '━━━━━━━━━━━━━━━━━━━━\n'
//     message += `💰 *Total initial: ${totalInitial.toLocaleString()} FCFA*\n`
//     if (promoInfo) {
//       message += `🎟️ Réduction (${promoInfo.code}): -${promoInfo.discount_percent}%\n`
//     }
//     message += `✅ *TOTAL FINAL: ${totalFinal.toLocaleString()} FCFA*\n\n`
//     message += 'Merci pour votre commande elle sera traitée dans les plus brefs délais. \n'
//     // message += '📦 La livraison se fera à l\'adresse indiquée.\n'
//     message += '💳le Paiement des soins et de la livraison se fera à la réception '

//     return message
//   }

//   const openWhatsAppOrder = (
//     items: CartItem[],
//     totalFinal: number,
//     formData?: OrderFormData,
//     promoInfo?: PromoInfo
//   ): void => {
//     const message = formatOrderMessage(items, totalFinal, formData, promoInfo)
//     const encodedText = encodeURIComponent(message)
//     const phoneNumber = '2250701781701'
//     const url = `https://wa.me/${phoneNumber}?text=${encodedText}`
//     window.open(url, '_blank', 'noopener,noreferrer')
//   }

//   return { 
//     openWhatsAppOrder
//   }
// }


// hooks/useWhatsAppOrder.ts
import { CartItem } from '../types'

interface OrderFormData {
  name: string
  phone: string
  deliveryAddress: string
}

interface PromoInfo {
  code: string
  discount_percent: number
}

/** Limite URL ~2000 caractères - on garde ~1800 pour le texte encodé */
const MAX_ENCODED_LENGTH = 1800

export const useWhatsAppOrder = () => {
  const formatOrderMessage = (
    items: CartItem[],
    totalFinal: number,
    formData?: OrderFormData,
    promoInfo?: PromoInfo
  ): string => {
    const totalInitial = items.reduce((sum, i) => sum + i.price * i.quantity, 0)

    // 1. TOUS LES CHAMPS DU FORMULAIRE - jamais de champ oublié
    let message = '*NOUVELLE COMMANDE*\n\n'
    if (formData) {
      const name = String(formData.name ?? '').trim()
      const phone = String(formData.phone ?? '').trim()
      const lieu = String(formData.deliveryAddress ?? '').trim()
      message += '--- Informations client ---\n'
      message += `Nom: ${name}\n`
      message += `Telephone: ${phone}\n`
      message += `Lieu de livraison: ${lieu}\n\n`
    }

    // 2. Détails de la commande
    message += '--- Détails ---\n'
    items.forEach((item, index) => {
      const itemTotal = item.price * item.quantity
      message += `${index + 1}. ${item.quantity}x ${item.name} - ${itemTotal.toLocaleString()} FCFA\n`
    })

    // 3. Total et promo
    message += '\n--- Total ---\n'
    message += `Sous-total: ${totalInitial.toLocaleString()} FCFA\n`
    if (promoInfo) {
      message += `Reduction (${promoInfo.code}): -${promoInfo.discount_percent}%\n`
    }
    message += `*TOTAL FINAL: ${totalFinal.toLocaleString()} FCFA*\n\n`
    message += 'Merci pour votre commande elle sera traitée dans les plus brefs délais.\n'
    message += 'le Paiement des soins et de la livraison se fera à la réception'

    return message
  }

  const openWhatsAppOrder = (
    items: CartItem[],
    totalFinal: number,
    formData?: OrderFormData,
    promoInfo?: PromoInfo
  ): void => {
    const rawMessage = formatOrderMessage(items, totalFinal, formData, promoInfo)
    const normalized = rawMessage.normalize('NFC')

    // Encodage simple et fiable - pas de remplacement %2A qui peut casser l'URL
    let encodedText = encodeURIComponent(normalized)

    // Si l'URL dépasse la limite, version courte mais TOUS les champs du formulaire gardés
    if (encodedText.length > MAX_ENCODED_LENGTH && formData) {
      const name = String(formData.name ?? '').trim()
      const phone = String(formData.phone ?? '').trim()
      const lieu = String(formData.deliveryAddress ?? '').trim()
      let shortMsg = '*NOUVELLE COMMANDE*\n\n'
      shortMsg += '--- Informations client ---\n'
      shortMsg += `Nom: ${name}\n`
      shortMsg += `Telephone: ${phone}\n`
      shortMsg += `Lieu de livraison: ${lieu}\n\n`
      shortMsg += '--- Articles ---\n'
      shortMsg += items.map((i, idx) => `${idx + 1}. ${i.quantity}x ${i.name}`).join('\n')
      shortMsg += '\n\n--- Total ---\n'
      if (promoInfo) {
        shortMsg += `Reduction (${promoInfo.code}): -${promoInfo.discount_percent}%\n`
      }
      shortMsg += `*TOTAL FINAL: ${totalFinal.toLocaleString()} FCFA*\n\n`
      shortMsg += 'Merci pour votre commande elle sera traitée dans les plus brefs délais.\n'
      shortMsg += 'le Paiement des soins et de la livraison se fera à la réception'
      encodedText = encodeURIComponent(shortMsg.normalize('NFC'))
    }

    const phoneNumber = '2250701781701'
    const url = `https://wa.me/${phoneNumber}?text=${encodedText}`

    // Ouverture directe - window.open peut être bloqué; fallback sur location pour garantir l'ouverture
    const w = window.open(url, '_blank', 'noopener,noreferrer')
    if (!w || w.closed) {
      window.location.href = url
    }
  }
  
  return { openWhatsAppOrder }
}