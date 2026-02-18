//
//  PlannerTableViewCell.swift
//  Summit
//
//  Created by Akhil Boda on 11/10/2025.
//

import UIKit

class PlannerTableViewCell: UITableViewCell {
    @IBOutlet weak var unitCodeLabel: UILabel!
    @IBOutlet weak var unitNameLabel: UILabel!
    @IBOutlet weak var semesterLabel: UILabel!
    @IBOutlet weak var yearLabel: UILabel!
    @IBOutlet weak var creditPointsLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
