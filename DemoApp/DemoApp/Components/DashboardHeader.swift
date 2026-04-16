//
//  DashboardHeader.swift
//  DemoApp
//
//  Created by Chris Ng on 2026-04-16.
//  Copyright © 2026 Chris Ng. All rights reserved.
//

import SwiftUI

struct DashboardHeader: View {
    let title: String

    var body: some View {
        Text(title).font(.headline)
    }
}
