import UIKit

class OverlayView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = true
        backgroundColor = .clear
        setupHeader()
        setupBottomBar()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setupHeader() {
        let header = UIImageView(image: UIImage(named: "photo_box_0"))
        header.contentMode = .scaleAspectFit
        header.translatesAutoresizingMaskIntoConstraints = false
        addSubview(header)

        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 12),
            header.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            header.widthAnchor.constraint(equalToConstant: 87),
            header.heightAnchor.constraint(equalToConstant: 101),
        ])
    }

    private func setupBottomBar() {
        let bar = UIStackView()
        bar.axis = .horizontal
        bar.spacing = 12
        bar.alignment = .center
        bar.distribution = .equalSpacing
        bar.translatesAutoresizingMaskIntoConstraints = false
        addSubview(bar)

        // Bottom bar background
        let bgView = UIImageView(image: UIImage(named: "main_bg"))
        bgView.contentMode = .scaleToFill
        bgView.translatesAutoresizingMaskIntoConstraints = false
        insertSubview(bgView, belowSubview: bar)

        let buttons: [(normal: String, highlighted: String)] = [
            ("btn_book", "btn_book_click"),
            ("btn_rank", "btn_rank_click"),
            ("btn_mixture", "btn_mixture_click"),
            ("btn_money_main", "btn_money_main_click"),
            ("btn_tehui", "btn_tehui_click"),
        ]

        for (normal, highlighted) in buttons {
            let btn = UIButton(type: .custom)
            btn.setImage(UIImage(named: normal), for: .normal)
            btn.setImage(UIImage(named: highlighted), for: .highlighted)
            btn.translatesAutoresizingMaskIntoConstraints = false
            btn.widthAnchor.constraint(equalToConstant: 60).isActive = true
            btn.heightAnchor.constraint(equalToConstant: 60).isActive = true
            bar.addArrangedSubview(btn)
        }

        NSLayoutConstraint.activate([
            bar.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor, constant: -8),
            bar.centerXAnchor.constraint(equalTo: centerXAnchor),
            bar.heightAnchor.constraint(equalToConstant: 60),
            bgView.centerXAnchor.constraint(equalTo: bar.centerXAnchor),
            bgView.centerYAnchor.constraint(equalTo: bar.centerYAnchor),
            bgView.widthAnchor.constraint(equalTo: bar.widthAnchor, constant: 40),
            bgView.heightAnchor.constraint(equalToConstant: 46),
        ])
    }
}
