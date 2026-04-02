import SwiftUI

struct StarRatingView: View {
    let label: String
    @Binding var rating: Int
    var maxRating = 5

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            HStack(spacing: 4) {
                ForEach(1...maxRating, id: \.self) { star in
                    Image(systemName: star <= rating ? "star.fill" : "star")
                        .foregroundStyle(star <= rating ? .yellow : .gray.opacity(0.4))
                        .onTapGesture {
                            rating = star
                        }
                }
            }
            .font(.title3)
        }
    }
}

struct StarDisplayView: View {
    let rating: Int
    var maxRating = 5

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...maxRating, id: \.self) { star in
                Image(systemName: star <= rating ? "star.fill" : "star")
                    .foregroundStyle(star <= rating ? .yellow : .gray.opacity(0.4))
            }
        }
        .font(.caption)
    }
}
