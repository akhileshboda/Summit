//
//  DeadlineTableViewCell.swift
//  Summit
//
//  Created by Akhil Boda on 14/9/2025.
//

import UIKit

class DeadlineTableViewCell: UITableViewCell {
    @IBOutlet weak var unitCode: UILabel!
    @IBOutlet weak var assessment: UILabel!
    @IBOutlet weak var due: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
