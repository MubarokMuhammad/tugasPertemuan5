# Stream Chat SDK - Original Attachment Implementation Guide

## Overview
Implementasi ini memungkinkan Anda untuk menampilkan attachment yang sudah dihapus dari `extraData["original_attachment"]` dalam Stream Chat SDK, dengan flow yang simple dan tanpa badge "Original".

## Flow Logic

### 1. Normal Display (`isFromModeration = false`)
- Menampilkan attachment normal seperti biasa
- Tidak ada perubahan dari behavior default Stream Chat

### 2. Moderated Content Display (`isFromModeration = true`)
- Jika `content.type == .deleted`: Menampilkan attachment dari `extraData["original_attachment"]`
- Attachment ditampilkan tanpa badge "Original"
- Attachment terlihat seperti attachment asli

## Key Components

### ASChatMessageContentView Class
```swift
final class ASChatMessageContentView: ChatMessageContentView {
    var isFromModeration: Bool = false {
        didSet {
            updateContent()
        }
    }
}
```

### Core Methods

#### 1. `handleAttachmentDisplay()`
Mengatur logic utama untuk menentukan attachment mana yang ditampilkan:
- Normal attachment vs restored attachment dari extraData

#### 2. `displayOriginalAttachmentFromExtraData()`
Mengambil dan menampilkan attachment dari `extraData["original_attachment"]`:
- Parse data dari extraData
- Convert kembali ke format ChatMessageAttachment
- Display attachment tanpa badge

#### 3. `convertExtraDataToAttachment()`
Konversi data dari extraData kembali ke format attachment:
```swift
private func convertExtraDataToAttachment(_ extraData: RawJSON) -> ChatMessageAttachment? {
    do {
        let data = try JSONSerialization.data(withJSONObject: extraData.value)
        let attachment = try JSONDecoder().decode(ChatMessageAttachment.self, from: data)
        return attachment
    } catch {
        print("Error converting extraData to attachment: \(error)")
        return nil
    }
}
```

#### 4. `createAttachmentView()`
Membuat attachment view berdasarkan type:
- Image: `ChatMessageImageAttachmentView` dengan badge hidden
- Video: `ChatMessageVideoAttachmentView`
- File: `ChatMessageFileAttachmentView`

## Usage Example

### 1. Backup Attachment sebelum dihapus
```swift
// Sebelum menghapus message, backup attachment
chatMessageContentView.backupAttachmentToExtraData()

// Kemudian hapus message dengan API Stream Chat
chatClient.messageController(cid: channelId, messageId: messageId).deleteMessage()
```

### 2. Set Moderation Flag
```swift
// Ketika ingin menampilkan original attachment
chatMessageContentView.isFromModeration = true

// Ketika ingin kembali ke normal
chatMessageContentView.isFromModeration = false
```

## Integration Steps

### 1. Ganti ChatMessageContentView dengan ASChatMessageContentView
```swift
// Di ChatChannelVC atau custom implementation
func makeMessageContentView() -> ChatMessageContentView {
    return ASChatMessageContentView()
}
```

### 2. Set Moderation Flag berdasarkan kondisi
```swift
// Contoh: berdasarkan user role atau message status
if userIsAdmin && message.type == .deleted {
    messageContentView.isFromModeration = true
}
```

### 3. Backup Attachment sebelum Delete
```swift
// Sebelum delete message
messageContentView.backupAttachmentToExtraData()
```

## Important Notes

### 1. ExtraData Format
- Original attachment disimpan sebagai JSON dalam `extraData["original_attachment"]`
- Format tetap kompatibel dengan ChatMessageAttachment

### 2. Badge Hiding
- Badge "Original" di-hidden dengan `imageView.badgeView?.isHidden = true`
- Attachment terlihat seperti attachment normal

### 3. Performance Considerations
- Konversi JSON dilakukan on-demand saat `isFromModeration = true`
- Tidak ada overhead saat mode normal

### 4. Error Handling
- Graceful fallback jika extraData tidak ada atau corrupt
- Console logging untuk debugging

## Customization Options

### 1. Custom Badge Text
Jika ingin menampilkan badge custom:
```swift
// Ganti di createAttachmentView()
imageView.badgeView?.text = "Restored"
imageView.badgeView?.isHidden = false
```

### 2. Multiple Attachments
Untuk support multiple attachments:
```swift
// Modify extraData structure
extraData["original_attachments"] = RawJSON(attachmentsArray)
```

### 3. Different Attachment Types
Tambahkan support untuk attachment types lain:
```swift
case .audio:
    let audioView = ChatMessageAudioAttachmentView()
    audioView.content = attachment
    return audioView
```

## Troubleshooting

### 1. Attachment tidak muncul
- Check apakah `extraData["original_attachment"]` ada
- Verify JSON format valid
- Check console untuk error messages

### 2. Badge masih muncul
- Pastikan `badgeView?.isHidden = true` dipanggil
- Check apakah attachment view sudah dibuat dengan benar

### 3. Layout issues
- Verify constraint setup di `layoutAttachmentView()`
- Check apakah `attachmentContainerView` sudah ada

## Testing

### Unit Test Example
```swift
func testOriginalAttachmentDisplay() {
    let contentView = ASChatMessageContentView()
    contentView.isFromModeration = true
    
    // Setup message with extraData
    let message = ChatMessage.mock(
        extraData: ["original_attachment": mockAttachmentData]
    )
    
    contentView.content = message
    
    // Verify attachment is displayed
    XCTAssertFalse(contentView.attachmentViews.isEmpty)
}
```

## Conclusion

Implementasi ini memberikan solusi yang clean dan simple untuk menampilkan original attachment dari extraData dengan flow yang jelas:
- Normal mode: attachment biasa
- Moderation mode: restored attachment tanpa badge
- Seamless switching antara kedua mode