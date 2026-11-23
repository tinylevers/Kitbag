import SwiftUI

/// One piece of other people's work that Kitbag ships or draws on, and where its licence text is.
private struct Credit: Identifiable {
  let id: String
  let name: String
  /// What it is used for.
  let purpose: LocalizedStringResource
  let licence: String
  let copyright: String
  /// The licence text: a file in the app bundle (`name.ext`), or nil when only a link is given.
  let file: (name: String, ext: String?)?
  let link: URL?
}

/// Settings > About > Licences: the licence of everything Kitbag contains, and the data credits. Kitbag has no third-party
/// code; a library or a data source that is added carries its own terms, which these texts have to come with the app.
struct LicensesView: View {
  @Environment(\.palette) private var palette

  private static let credits: [Credit] = [
    Credit(
      id: "kitbag", name: "Kitbag", purpose: LocalizedStringResource("This app", table: "Licenses"), licence: "GPL-3.0",
      copyright: "Copyright (c) 2026 Kosuke Satake", file: ("LICENSE", nil), link: nil)
  ]

  var body: some View {
    List {
      Section {
        Link(destination: URL(string: "https://open-meteo.com/")!) {
          VStack(alignment: .leading, spacing: 2) {
            Text(verbatim: "Open-Meteo").foregroundStyle(.primary)
            Text(
              "Weather data by Open-Meteo.com, under CC BY 4.0. Free for non-commercial use.", tableName: "Licenses"
            )
            .font(.footnote).foregroundStyle(Color.secondaryText)
          }
        }
        Link(destination: URL(string: "https://creativecommons.org/licenses/by/4.0/")!) {
          Text("Creative Commons Attribution 4.0", tableName: "Licenses")
        }
      } header: {
        Group {
          Text("Data", tableName: "Licenses")
        }
        .foregroundStyle(Color.secondaryText)
      }
      .listRowBackground(palette.card)

      Section {
        ForEach(Self.credits) { credit in
          NavigationLink {
            LicenseText(
              title: credit.name, licence: credit.licence, copyright: credit.copyright, file: credit.file)
          } label: {
            VStack(alignment: .leading, spacing: 2) {
              Text(verbatim: credit.name)
              Text("\(Text(credit.purpose)) · \(credit.licence)").font(.footnote).foregroundStyle(Color.secondaryText)
            }
          }
        }
      } header: {
        Group {
          Text("Software", tableName: "Licenses")
        }
        .foregroundStyle(Color.secondaryText)
      } footer: {
        Group {
          VStack(alignment: .leading, spacing: 8) {
            Link(destination: AppLinks.source) {
              Text("Source code", tableName: "Licenses").frame(minHeight: 44, alignment: .leading)
            }
            Text(
              "Kitbag is free software: you can redistribute it and change it under the terms of the GNU General Public License, version 3. It has no third-party code.",
              tableName: "Licenses")
            // The notice the licence itself asks a program to show; it is the licence's own wording, so it is not translated.
            Text(
              verbatim:
                "This program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for more details."
            )
            Text(
              "The copy of Kitbag from the App Store is licensed to you under Apple's standard Licensed Application End User License Agreement. The source code is free software under the GNU General Public License, version 3.",
              tableName: "Licenses")
            Text(
              "It was built with AI assistance. What it sends over the network is listed in the privacy policy.",
              tableName: "Licenses")
          }
        }
        .foregroundStyle(Color.secondaryText)
      }
      .listRowBackground(palette.card)
    }
    .scrollContentBackground(.hidden)
    .themedScreen()
    .navigationTitle(Text("Licences", tableName: "Licenses"))
    .navigationBarTitleDisplayMode(.inline)
  }
}

/// The text of one licence, in a monospaced face, with its copyright line.
private struct LicenseText: View {
  let title: String
  let licence: String
  let copyright: String
  let file: (name: String, ext: String?)?

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 12) {
        Text(verbatim: copyright).font(.subheadline.weight(.semibold))
        Text(verbatim: licence).font(.footnote).foregroundStyle(Color.secondaryText)
        if let text {
          Text(verbatim: text).font(.system(.caption, design: .monospaced)).textSelection(.enabled)
        } else {
          Text("The text of this licence is in the source repository.", tableName: "Licenses")
            .font(.footnote).foregroundStyle(Color.secondaryText)
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      .padding(16)
    }
    .themedScreen()
    .navigationTitle(Text(verbatim: title))
    .navigationBarTitleDisplayMode(.inline)
  }

  private var text: String? {
    guard let file, let url = Bundle.main.url(forResource: file.name, withExtension: file.ext) else { return nil }
    return try? String(contentsOf: url, encoding: .utf8)
  }
}
