import 'dart:convert';

import 'package:http/http.dart' as http;

var url2 = Uri.parse('https://pokeapi.co/api/v2/pokemon/1');

Future<void> fetchPokemon() async {
    var response = await http.get(url2);
    var data = jsonDecode(response.body);

}
