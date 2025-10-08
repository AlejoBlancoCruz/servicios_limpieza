import 'package:flutter/material.dart';
import 'package:hogar_brillante/models/cleaning_service.dart';
import 'package:hogar_brillante/data/servicio_servicio.dart';
import 'package:hogar_brillante/widgets/company_logo.dart';
import 'package:hogar_brillante/data/select_servicios.dart';
import 'contact_form_page.dart';

class ServiciosListView extends StatefulWidget {
  const ServiciosListView({super.key});

  @override
  State<ServiciosListView> createState() => _ServiciosListViewState();
}

class _ServiciosListViewState extends State<ServiciosListView> {
  final ServicioService _servicioService = ServicioService();
  List<Servicio> servicios = [];
  bool isLoading = true;
  final Set<int> _serviciosSeleccionados = {};

  void _toggleSeleccionServicio(int servicioId) {
    setState(() {
      // Si el Set YA contiene el ID, lo quitamos.
      if (_serviciosSeleccionados.contains(servicioId)) {
        _serviciosSeleccionados.remove(servicioId);
      }
      // Si el Set NO lo contiene, lo añadimos.
      else {
        _serviciosSeleccionados.add(servicioId);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _cargarServicios();
  }

  Future<void> _cargarServicios() async {
    try {
      final listaServicios = await _servicioService.obtenerServicios();
      if (mounted) {
        // Verifica que el widget aún esté montado
        setState(() {
          servicios = listaServicios;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        // Verifica que el widget aún esté montado
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar servicios: $e')),
        );
      }
    }
  }

  void _onPressed() async {
    if (_serviciosSeleccionados.isNotEmpty) {
      final List<SelectedServiceInfo> listaDeServiciosSeleccionados = [];
      for (int servicioIdInt in _serviciosSeleccionados) {
        try {
          // firstWhere es un método que busca el primer elemento en una lista que cumpla con una condición específica.
          final servicio = servicios.firstWhere((s) => s.id == servicioIdInt);
          final infoParaEnviar = SelectedServiceInfo(
            id: servicio.id.toString(),
            title: servicio.titulo,
          );
          listaDeServiciosSeleccionados.add(infoParaEnviar);
          // debugPrint(
          //     'Servicio seleccionado: ${servicio.id} - ${servicio.titulo}');
        } catch (e) {
          debugPrint('No se encontró el servicio con ID: $servicioIdInt');
        }
      }
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ContactFormPage(
            selectedServicesInfo: listaDeServiciosSeleccionados,
          ),
        ),
      );
      if (!mounted) return;
      if (result == true) {
        // Si la página de contacto devolvió 'true', limpiamos.
        setState(() {
          // 3. LIMPIAR LA VARIABLE DE ESTADO que controla los checkboxes
          _serviciosSeleccionados.clear();
        });
        // Opcional: Mostrar un SnackBar de éxito
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content:
                Text('Solicitud enviada con éxito y selección reiniciada.'),
          ),
        );
      } else {
        // Si no se devolvió 'true' (ej: el usuario pulsó atrás)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Botón pulsado: hay servicios seleccionados'),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debe elegir al menos un servicio')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: CompanyLogo(
          fontSize: 25,
          textColor: theme.colorScheme.onPrimary,
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: servicios.length,
                    itemBuilder: (context, index) {
                      final servicio = servicios[index];
                      if (servicio.id == null) return const SizedBox.shrink();
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 16,
                        ),
                        child: InkWell(
                          onTap: () {
                            if (servicio.id != null) {
                              _toggleSeleccionServicio(servicio.id!);
                            }
                          },
                          child: SizedBox(
                            height: 250,
                            child: Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Image.network(
                                    servicio.imagen,
                                    width: 200,
                                    height: 200,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    margin: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.blue,
                                        width: 2.0,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      color: Colors.grey[200],
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8.0,
                                          ),
                                          child: Text(
                                            servicio.titulo,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8.0,
                                          ),
                                          child: Text(
                                            servicio.descripcion,
                                            style:
                                                const TextStyle(fontSize: 16),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Checkbox(
                                      value: _serviciosSeleccionados
                                          .contains(servicio.id),
                                      onChanged: (bool? value) {
                                        if (servicio.id != null) {
                                          _toggleSeleccionServicio(
                                              servicio.id!);
                                        }
                                      },
                                    ),
                                    const Text(
                                      'Click aquí para seleccionar',
                                      style: TextStyle(fontSize: 12),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: _onPressed,
              child: const Text('Contratar servicio'),
            ),
          ),
        ],
      ),
    );
  }
}
