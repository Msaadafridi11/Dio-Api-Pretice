import 'dart:convert';

import 'package:dio_api_integration/Models/movies.dart';
import 'package:dio_api_integration/Models/video_model.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class MovieScreen extends StatefulWidget {
  const MovieScreen({super.key});

  @override
  State<MovieScreen> createState() => _MovieScreenState();
}
String message = '';
class _MovieScreenState extends State<MovieScreen> {


  Future<Movies> fetchMovies() async {
    final response = await Dio().get(
      'https://api.themoviedb.org/3/movie/popular',
      queryParameters: {
        'api_key': '3515b162a118a2f065ef8001ad281b27',
      },
    );

    return Movies.fromJson(response.data);
  }

  Future<String?> fetchTrailer(int movieId)async{
    final responce = await Dio().get(
        'https://api.themoviedb.org/3/movie/$movieId/videos',
      queryParameters: {
        'api_key': '3515b162a118a2f065ef8001ad281b27',
      }
    );
  final videoModel= VideoModel.fromJson(responce.data);
  if(videoModel.results !=null){
    for (var video in videoModel.results!) {
      if (video.type?.toLowerCase() == "trailer" &&
          video.site?.toLowerCase() == "youtube") {
        return video.key;
      }
    }
  }
    return null;
  }


  Future<Movies> fetchTrending() async {
    final response = await Dio().get(
      'https://api.themoviedb.org/3/trending/movie/day',
      queryParameters: {
        'api_key': '3515b162a118a2f065ef8001ad281b27',
      },
    );
    return Movies.fromJson(response.data);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
  appBar: AppBar(
    backgroundColor: Colors.blue,
    title: Center(child: Text('Dio Api')),
  ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Popular Section
            Padding(
              padding: EdgeInsets.all(8),
              child: Text("Popular Movies",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),

            FutureBuilder<Movies>(
              future: fetchMovies(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }

                final movies = snapshot.data!.results ?? [];

                return SizedBox(
                  height: 250,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: movies.length,
                    itemBuilder: (context, index) {
                      final movie = movies[index];
                      return Container(
                        width: 150,
                        margin: EdgeInsets.all(8),
                        child: Image.network(
                          'https://image.tmdb.org/t/p/w200${movie.posterPath}',
                          fit: BoxFit.cover,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            Padding(
              padding: EdgeInsets.all(8),
              child: Text("Trailer Movies",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),




            // Trending Section
            Padding(
              padding: EdgeInsets.all(8),
              child: Text("Trending Movies",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),

            FutureBuilder<Movies>(
              future: fetchTrending(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }

                final movies = snapshot.data!.results ?? [];

                return ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: movies.length,
                  itemBuilder: (context, index) {
                    final movie = movies[index];

                    return ListTile(
                      leading: Image.network(
                        'https://image.tmdb.org/t/p/w200${movie.posterPath}',
                      ),
                      title: Text(movie.title ?? ''),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}