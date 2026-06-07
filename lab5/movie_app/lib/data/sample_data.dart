import '../models/movie.dart';

// Dữ liệu mẫu tĩnh — không dùng API
const List<Movie> sampleMovies = [
  Movie(
    id: '1',
    title: 'Dune: Part Two',
    posterUrl: 'https://images.unsplash.com/photo-1547826039-bfc35e0f1ea8?w=600',
    overview:
        'Paul Atreides unites with Chani and the Fremen while seeking revenge against '
        'the conspirators who destroyed his family.',
    genres: ['Sci-Fi', 'Adventure', 'Drama'],
    rating: 8.6,
    trailers: [
      Trailer(id: 't1', name: 'Official Trailer #1'),
      Trailer(id: 't2', name: 'IMAX Sneak Peek'),
    ],
  ),
  Movie(
    id: '2',
    title: 'Deadpool & Wolverine',
    posterUrl: 'https://images.unsplash.com/photo-1518676590629-3dcbd9c5a5c9?w=600',
    overview:
        'The multiverse gets messy when Wade Wilson teams up with Wolverine for a '
        'not-so-family-friendly mission.',
    genres: ['Action', 'Comedy'],
    rating: 8.3,
    trailers: [
      Trailer(id: 't3', name: 'Red Band Trailer'),
      Trailer(id: 't4', name: 'Behind the Scenes'),
    ],
  ),
  Movie(
    id: '3',
    title: 'Oppenheimer',
    posterUrl: 'https://images.unsplash.com/photo-1446776811953-b23d57bd21aa?w=600',
    overview:
        'The story of J. Robert Oppenheimer and his role in the development of the '
        'atomic bomb during World War II.',
    genres: ['Biography', 'Drama', 'History'],
    rating: 8.9,
    trailers: [
      Trailer(id: 't5', name: 'Official Teaser'),
      Trailer(id: 't6', name: 'Final Trailer'),
    ],
  ),
];
