import UIKit

protocol SenderViewControllerProtocol: AnyObject  {
	func updateView()
}

final class SenderViewController: UIViewController {
	
	private let senderContentView: UIView & SenderContentViewProtocol & KeyboardManagerDependencies
	private let presenter: SenderPresenterProtocol
	private var keyboardManager: KeyboardManager?
	
	init(
		senderContentView: UIView & SenderContentViewProtocol & KeyboardManagerDependencies,
		presenter: SenderPresenterProtocol
	) {
		self.senderContentView = senderContentView
		self.presenter = presenter
		
		super.init(nibName: nil, bundle: nil)
	}
	
	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}
	
	override func loadView() {
		self.view = senderContentView
	}
	
	override func viewDidLoad() {
		super.viewDidLoad()
		
		userEnteredSenderData()
		keyboardManager = KeyboardManager(dependencies: senderContentView)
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
	
	func userEnteredSenderData() {
		senderContentView.completionHandler = { (surname, name, patronymic, phone) in
			self.presenter.userEnteredSenderData(surname, name, patronymic, phone)
		}
	}
}

extension SenderViewController: SenderViewControllerProtocol {
	func updateView() {
		
	}
}
