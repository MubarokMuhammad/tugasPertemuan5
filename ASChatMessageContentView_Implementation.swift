import UIKit
import StreamChat
import StreamChatUI

final class ASChatMessageContentView: ChatMessageContentView {
    
    var isFromModeration: Bool = false {
        didSet {
            updateContent()
        }
    }
    
    override func updateContent() {
        super.updateContent()
        handleAttachmentDisplay()
    }
    
    private func handleAttachmentDisplay() {
        guard let content = content else { return }
        
        // Flow 1: Normal attachment display when not from moderation
        if !isFromModeration {
            return // Default behavior
        }
        
        // Flow 2: Display original attachment when message is deleted and from moderation
        if isFromModeration && content.type == .deleted {
            displayOriginalAttachmentFromExtraData()
        }
    }
    
    private func displayOriginalAttachmentFromExtraData() {
        guard let content = content,
              let extraData = content.extraData,
              let originalAttachmentData = extraData["original_attachment"] else {
            return
        }
        
        if let originalAttachment = convertExtraDataToAttachment(originalAttachmentData) {
            displayRestoredAttachment(originalAttachment)
        }
    }
    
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
    
    private func displayRestoredAttachment(_ attachment: ChatMessageAttachment) {
        // Remove existing attachment views
        attachmentViews.forEach { $0.removeFromSuperview() }
        attachmentViews.removeAll()
        
        // Create attachment view without "Original" badge
        if let attachmentView = createAttachmentView(for: attachment) {
            attachmentContainerView.addSubview(attachmentView)
            attachmentViews.append(attachmentView)
            layoutAttachmentView(attachmentView)
        }
    }
    
    private func createAttachmentView(for attachment: ChatMessageAttachment) -> UIView? {
        switch attachment.type {
        case .image:
            let imageView = ChatMessageImageAttachmentView()
            imageView.content = attachment
            // Hide badge to avoid showing "Original"
            imageView.badgeView?.isHidden = true
            return imageView
        case .video:
            let videoView = ChatMessageVideoAttachmentView()
            videoView.content = attachment
            return videoView
        case .file:
            let fileView = ChatMessageFileAttachmentView()
            fileView.content = attachment
            return fileView
        default:
            return nil
        }
    }
    
    private func layoutAttachmentView(_ attachmentView: UIView) {
        attachmentView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            attachmentView.leadingAnchor.constraint(equalTo: attachmentContainerView.leadingAnchor),
            attachmentView.trailingAnchor.constraint(equalTo: attachmentContainerView.trailingAnchor),
            attachmentView.topAnchor.constraint(equalTo: attachmentContainerView.topAnchor),
            attachmentView.bottomAnchor.constraint(equalTo: attachmentContainerView.bottomAnchor)
        ])
    }
}

// MARK: - Backup Helper
extension ASChatMessageContentView {
    func backupAttachmentToExtraData() {
        guard let content = content, !content.attachments.isEmpty else { return }
        
        do {
            let attachmentData = try JSONEncoder().encode(content.attachments.first)
            let jsonObject = try JSONSerialization.jsonObject(with: attachmentData, options: [])
            
            var extraData = content.extraData ?? [:]
            extraData["original_attachment"] = RawJSON(jsonObject)
            
            // Update message with new extraData
            // Implementation depends on your StreamChat setup
            
        } catch {
            print("Error backing up attachment: \(error)")
        }
    }
}