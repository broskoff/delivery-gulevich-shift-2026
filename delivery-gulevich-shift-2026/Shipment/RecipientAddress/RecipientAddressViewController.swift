import UIKit

protocol RecipientAddressViewControllerProtocol: AnyObject {
	func updateView()
}

final class RecipientAddressViewController: UIViewController {
	
	private var recipientAddressContentView: UIView & RecipientAddressContentViewProtocol & KeyboardManagerDependencies
	private var presenter: RecipientAddressPresenterProtocol
	private var keyboardManager: KeyboardManager?
	
	init(recipientAddressContentView: UIView & RecipientAddressContentViewProtocol & KeyboardManagerDependencies,
		 presenter: RecipientAddressPresenterProtocol) {
		self.recipientAddressContentView = recipientAddressContentView
		self.presenter = presenter
		
		super.init(nibName: nil, bundle: nil)
	}
	
	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}
	
	override func loadView() {
		view = recipientAddressContentView
	}
	
	override func viewDidLoad() {
		super.viewDidLoad()
		
		keyboardManager = KeyboardManager(dependencies: recipientAddressContentView)
		
		userEnteredRecipientAddress()
		configureInfoTap()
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
	
	private func userEnteredRecipientAddress() {
		recipientAddressContentView.completionHandler = {
			[weak self] (street, house, apartment, note, leaveAtTheDoor) in
			self?.presenter.userEnteredAddress(street, house, apartment, note, leaveAtTheDoor)
		}
	}
	
	private func configureInfoTap() {
		recipientAddressContentView.onInfoTap = { [weak self] in
			self?.showLeaveAtTheDoorInfo()
		}
	}
	
	private func showLeaveAtTheDoorInfo() {
		let leaveAtTheDoorInfoViewController = LeaveAtTheDoorInfoViewController()
		leaveAtTheDoorInfoViewController.modalPresentationStyle = .custom
		
		present(leaveAtTheDoorInfoViewController, animated: true)
	}
}

extension RecipientAddressViewController: RecipientAddressViewControllerProtocol {
	func updateView() {
		
	}
}
