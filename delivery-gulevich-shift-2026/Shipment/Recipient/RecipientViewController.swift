import UIKit

protocol RecipientViewControllerProtocol: AnyObject  {
	func updateView()
}

final class RecipientViewController: UIViewController {
	
	private let presenter: RecipientPresenterProtocol
	private var recipientContentView: UIView & RecipientContentViewProtocol & KeyboardManagerDependencies
	private var keyboardManager: KeyboardManager?
	
	init(
		recipientContentView: UIView & RecipientContentViewProtocol & KeyboardManagerDependencies,
		presenter: RecipientPresenterProtocol
	) {
		self.recipientContentView = recipientContentView
		self.presenter = presenter
		
		super.init(nibName: nil, bundle: nil)
	}
	
	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}
	
	override func loadView() {
		self.view = recipientContentView
	}
	
	override func viewDidLoad() {
		super.viewDidLoad()
		
		keyboardManager = KeyboardManager(dependencies: recipientContentView)
		
		userEnteredRecipientData()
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
	
	func userEnteredRecipientData() {
		recipientContentView.completionHandler = { [weak self] (surname, name, patronymic, phone) in
			self?.presenter.userEnteredRecipientData(surname: surname, name: name, patronymic: patronymic, phone: phone)
		}
	}
}

extension RecipientViewController: RecipientViewControllerProtocol {
	func updateView() {
		
	}
}
