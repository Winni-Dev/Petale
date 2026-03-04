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

export const useWhatsAppOrder = () => {
  const formatOrderMessage = (
    items: CartItem[],
    totalFinal: number,
    formData?: OrderFormData,
    promoInfo?: PromoInfo
  ): string => {
    const totalInitial = items.reduce((sum, i) => sum + i.price * i.quantity, 0)
    let message = '🌟 *NOUVELLE COMMANDE*\n\n'

    if (formData) {
      const name = String(formData.name ?? '').trim()
      const phone = String(formData.phone ?? '').trim()
      const location = String(formData.deliveryAddress ?? '').trim()

      message += `📝 Nom: ${name || '-'}\n`
      message += `📱 Téléphone: ${phone || '-'}\n`
      message += `📍 Lieu de livraison: ${location || '-'}\n\n`
    }

    message += '━━━━━━━━━━━━━━━━━━━━\n'

    items.forEach((item, index) => {
      const itemTotal = item.price * item.quantity
      message += `${index + 1}. ${item.quantity}x ${item.name}\n`
      message += `   💰 ${item.price.toLocaleString()} FCFA × ${item.quantity} = ${itemTotal.toLocaleString()} FCFA\n\n`
    })

    message += '━━━━━━━━━━━━━━━━━━━━\n'
    message += `💰 *Total initial: ${totalInitial.toLocaleString()} FCFA*\n`
    if (promoInfo) {
      message += `🎟️ Réduction (${promoInfo.code}): -${promoInfo.discount_percent}%\n`
    }
    message += `✅ *TOTAL FINAL: ${totalFinal.toLocaleString()} FCFA*\n\n`
    message += 'Merci pour votre commande elle sera traitée dans les plus brefs délais.\n'
    message += '💳 le Paiement des soins et de la livraison se fera à la réception'

    return message
  }

  const openWhatsAppOrder = (
    items: CartItem[],
    totalFinal: number,
    formData?: OrderFormData,
    promoInfo?: PromoInfo
  ): void => {
    // 1. Générer le message
    const rawMessage = formatOrderMessage(items, totalFinal, formData, promoInfo)
    
    // 2. Normaliser le message en Unicode NFC (forme canonique composée)
    //    Cela garantit que les émojis sont correctement représentés
    const normalizedMessage = rawMessage.normalize('NFC')
    
    // 3. Encoder l'URI en préservant les caractères Unicode
    //    On utilise encodeURIComponent puis on restaure certains caractères
    //    pour assurer la compatibilité avec WhatsApp
    let encodedText = encodeURIComponent(normalizedMessage)
    
    // 4. Ajustements pour WhatsApp (optionnel mais recommandé)
    encodedText = encodedText
      .replace(/%2A/g, '*')     // Préserver les astérisques pour le gras
      .replace(/%0A/g, '%0A')    // Garder les sauts de ligne explicites
      .replace(/%20/g, '%20')    // Garder les espaces
      // Note: ne pas remplacer %20 par + car WhatsApp gère mieux %20
    
    const phoneNumber = '2250701781701'
    
    // 5. Utiliser l'API WhatsApp send au lieu de wa.me
    //    L'API /send gère mieux les caractères Unicode
    const url = `https://api.whatsapp.com/send?phone=${phoneNumber}&text=${encodedText}`
    
    // 6. Ouvrir dans un nouvel onglet
    window.open(url, '_blank', 'noopener,noreferrer')
  }
  
  // Version alternative avec gestion améliorée pour les anciens navigateurs
  const openWhatsAppOrderLegacy = (
    items: CartItem[],
    totalFinal: number,
    formData?: OrderFormData,
    promoInfo?: PromoInfo
  ): void => {
    const rawMessage = formatOrderMessage(items, totalFinal, formData, promoInfo)
    
    // Pour les navigateurs qui ne supportent pas bien normalize()
    try {
      const normalizedMessage = rawMessage.normalize ? rawMessage.normalize('NFC') : rawMessage
      
      // Double encodage pour garantir l'intégrité des caractères
      const encodedText = encodeURIComponent(encodeURIComponent(normalizedMessage))
      
      const phoneNumber = '2250701781701'
      const url = `https://api.whatsapp.com/send?phone=${phoneNumber}&text=${encodedText}`
      
      window.open(url, '_blank', 'noopener,noreferrer')
    } catch (error) {
      // Fallback en cas d'erreur d'encodage
      console.error('Erreur lors de l\'encodage du message WhatsApp:', error)
      
      // Solution de repli sans émojis
      const fallbackMessage = rawMessage.replace(/[^\x00-\x7F]/g, '') // Supprime les caractères non-ASCII
      const encodedText = encodeURIComponent(fallbackMessage)
      const phoneNumber = '2250701781701'
      const url = `https://api.whatsapp.com/send?phone=${phoneNumber}&text=${encodedText}`
      
      window.open(url, '_blank', 'noopener,noreferrer')
    }
  }

  return { 
    openWhatsAppOrder,
    openWhatsAppOrderLegacy // Optionnel: à utiliser si des problèmes persistent
  }
}