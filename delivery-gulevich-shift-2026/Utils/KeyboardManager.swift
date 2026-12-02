import UIKit

protocol KeyboardManagerDependencies: AnyObject {
	var keyboardScrollView: UIScrollView { get }
	var keyboardTextFields: [UITextField] { get }
}

final class KeyboardManager: NSObject {
	
	private let scrollView: UIScrollView
	private let textFields: [UITextField]
	private let originalContentInset: UIEdgeInsets
	private let tapGesture = UITapGestureRecognizer()
	private var isObservingKeyboard = false
	private var keyboardFrameInScrollView: CGRect?
	
	init(dependencies: KeyboardManagerDependencies) {
		self.scrollView = dependencies.keyboardScrollView
		self.textFields = dependencies.keyboardTextFields
		self.originalContentInset = dependencies.keyboardScrollView.contentInset
		super.init()
		
		tapGesture.delegate = self
		tapGesture.cancelsTouchesInView = false
		tapGesture.addTarget(self, action: #selector(dismissKeyboard))
		scrollView.addGestureRecognizer(tapGesture)
		
		for textField in textFields {
			textField.delegate = self
		}
	}
	
	func startObservingKeyboard() {
		guard isObservingKeyboard == false else { return }
			
		NotificationCenter.default.addObserver(self,
											   selector: #selector(keyboardWillShow),
											   name: UIResponder.keyboardWillShowNotification,
											   object: nil)
		
		NotificationCenter.default.addObserver(self,
											   selector: #selector(keyboardWillHide),
											   name: UIResponder.keyboardWillHideNotification,
											   object: nil)
		
		isObservingKeyboard = true
	}
	
	func stopObservingKeyboard() {
		guard isObservingKeyboard else { return }
		
		NotificationCenter.default.removeObserver(self,
												  name: UIResponder.keyboardWillShowNotification,
												  object: nil)
		
		NotificationCenter.default.removeObserver(self,
												  name: UIResponder.keyboardWillHideNotification,
												  object: nil)
		
		isObservingKeyboard = false
		scrollView.contentInset = originalContentInset
		keyboardFrameInScrollView = nil
	}
	
	private func scrollToActiveTextField() {
		let activeTextField = textFields.first { textField in
			textField.isFirstResponder
		}
		
		guard let activeTextField = activeTextField else { return }
		let activeTextFieldFrameInScrollView = scrollView.convert(activeTextField.bounds, from: activeTextField)
		
		guard let keyboard = keyboardFrameInScrollView else { return }
		let keyboardActiveTextFieldIntersection = keyboard.intersection(activeTextFieldFrameInScrollView)
		
		if !keyboardActiveTextFieldIntersection.isEmpty {
			scrollView.scrollRectToVisible(activeTextFieldFrameInScrollView, animated: true)
		}
	}
	
	@objc
	private func keyboardWillShow(notification: Notification) {
		guard let userInfo = notification.userInfo else { return }
		
		let keyboardFrameValue = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue
		guard let keyboardFrame = keyboardFrameValue?.cgRectValue else { return }
		let keyboardInScrollView = scrollView.convert(keyboardFrame, from: nil)
		let keyboardScrollViewIntersection = scrollView.bounds.intersection(keyboardInScrollView)
		
		let newBottomInset = originalContentInset.bottom + keyboardScrollViewIntersection.height
		var updatedContentInset = originalContentInset
		updatedContentInset.bottom = newBottomInset
		scrollView.contentInset = updatedContentInset
		
		keyboardFrameInScrollView = keyboardInScrollView
		
		scrollToActiveTextField()
	}
	
	@objc
	private func keyboardWillHide(notification: Notification) {
		scrollView.contentInset = originalContentInset
		keyboardFrameInScrollView = nil
	}
	
	@objc
	func dismissKeyboard() {
		let activeTextField = textFields.first { textField in
			textField.isFirstResponder
		}
		
		guard let activeTextField = activeTextField else { return }
		activeTextField.resignFirstResponder()
	}
	
	deinit {
		scrollView.removeGestureRecognizer(tapGesture)
		scrollView.contentInset = originalContentInset
	}
}

extension KeyboardManager: UITextFieldDelegate {
	func textFieldShouldReturn(_ textField: UITextField) -> Bool {
		guard
			let currentIndex = textFields.firstIndex(of: textField),
			currentIndex + 1 < textFields.count
				else {
			textField.resignFirstResponder()
			return false
		}
		
		let nextField = textFields[currentIndex + 1]
		nextField.becomeFirstResponder()
		scrollToActiveTextField()
		
		return true
	}
}

extension KeyboardManager: UIGestureRecognizerDelegate {
	func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
		guard let currentView = touch.view else { return true }
		
		let touchIsInsideTextField = textFields.contains { textField in
			currentView.isDescendant(of: textField)
		}
		
		return !touchIsInsideTextField
	}
}
