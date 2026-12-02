import UIKit

protocol SenderAddressViewProtocol: AnyObject {
	func updateView()
}

final class SenderAddressViewController: UIViewController {
	
	private let senderAddressContentView: UIView & SenderAddressContentViewProtocol & KeyboardManagerDependencies
	private let presenter: SenderAddressPresenterProtocol
	private var keyboardManager: KeyboardManager?
	
	init(
		senderAddressContentView: UIView & SenderAddressContentViewProtocol & KeyboardManagerDependencies,
		presenter: SenderAddressPresenterProtocol
	) {
		self.senderAddressContentView = senderAddressContentView
		self.presenter = presenter
		
		super.init(nibName: nil, bundle: nil)
	}
	
	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}
	
	override func loadView() {
		self.view = senderAddressContentView
	}
	
	override func viewDidLoad() {
		super.viewDidLoad()
		
		keyboardManager = KeyboardManager(dependencies: senderAddressContentView)
		
		userEnteredAddress()
	}
	
	override func viewWillAppear(_ animated: Bool) {
		super.viewWillAppear(animated)
		keyboardManager?.startObservingKeyboard()
	}
	
	override func viewWillDisappear(_ animated: Bool) {
		super.viewWillDisappear(animated)
		keyboardManager?.dismissKeyboard()
		keyboardManager?.stopObservingKeyboard()
	}
	
	func userEnteredAddress() {
		senderAddressContentView.completionHandler = { (street, house, apartment, note) in
			self.presenter.userEnteredAddress(street, house, apartment, note)
		}
	}
}

extension SenderAddressViewController: SenderAddressViewProtocol {
	func updateView() {
		
	}
}
