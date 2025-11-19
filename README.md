# 📝 RedditPostApp

## Aplicación Cliente de iOS para Explorar Entradas Principales de Reddit

La aplicación consume el *feed* principal de `/r/top` de Reddit y lo presenta en una interfaz moderna con una arquitectura robusta y características avanzadas.

---

## 🚀 Instrucciones de Compilación y Ejecución

1.  **Clonar el Repositorio:**
    ```bash
    git clone https://github.com/RicSanIosDev/RedditApp.git
    cd RedditPostApp
    ```

2.  **Instalar Dependencias:** Este proyecto utiliza **Swift Package Manager (SPM)**. No se requiere ninguna acción manual (como `pod install`).

3.  **Requisitos de Xcode:**
    * Xcode 15.0 o superior.
    * Versión mínima de iOS: iOS 17.0

4.  **Abrir y Ejecutar:**
    * Abre el archivo `RedditPostApp.xcodeproj` en Xcode.
    * Selecciona un simulador o dispositivo (ej. iPhone 15 Pro).
    * Presiona `Cmd + R` para compilar y ejecutar la aplicación.

---

## 🏗️ Arquitectura Elegida: MVVM-C (Model-View-ViewModel-Coordinator)

Se ha implementado la arquitectura **Model-View-ViewModel-Coordinator (MVVM-C)** para garantizar una clara **separación de responsabilidades**, escalabilidad y una alta testabilidad.

* **View (SwiftUI):** Capa de UI (`PostListView`, `PostDetailView`, etc.). Es reactiva y observa el estado del ViewModel.
* **ViewModel (`@MainActor`):** Contiene la lógica de presentación y el estado de la UI (propiedades `@Published`). Está aislado en el `MainActor` para gestionar el estado de forma segura.
* **Model/Data Layer (Use Cases & Repositories):** Contiene la lógica de negocio y la abstracción del origen de datos.
* **Coordinator (`AppCoordinator`):** Centraliza toda la lógica de **navegación** (usando `NavigationStack` y `NavigationPath`) y se encarga de la **inyección de dependencias** para los ViewModels.

### 🔄 Asincronía y Concurrencia

Se utiliza una combinación moderna de paradigmas de Swift:
* **Combine:** Se utiliza en la capa de datos (`Repositories` y `UseCases`) para manejar flujos de datos asíncronos y errores.
* **Swift Concurrency (`async/await`):** Empleado en los `ViewModels` y `Views` para consumir los flujos de Combine de manera secuencial y legible, utilizando una extensión `await()` para `AnyPublisher`.

---

## 📚 Librerías de Terceros Utilizadas

| Librería | Gestor | Propósito |
| :--- | :--- | :--- |
| **Alamofire** | SPM | Consumo eficiente de servicios web y manejo de peticiones HTTP. |
| **SDWebImageSwiftUI** | SPM | Carga asíncrona, *caching* y visualización optimizada de imágenes en SwiftUI. |

---

## ✨ Retos Opcionales Implementados

Se han implementado los siguientes dos retos opcionales, marcados como requisito del ejercicio:

### 1. Detalle de la Entrada

* **Navegación:** Gestionada por el `AppCoordinator`, que navega de la lista (`PostListView`) a la vista de detalle (`PostDetailView`).
* **Contenido:** Muestra el título completo, la imagen, autor, subreddit, comentarios y la fecha formateada.
* **Interacción:** Incluye un `Link` para **"Ver Post Original en Reddit"** que abre la URL en un navegador externo.

### 2. Pull-to-Refresh + Infinite Scroll (Paginación Infinita)

* **Pull-to-Refresh:** Implementado con el modificador `.refreshable` de SwiftUI para recargar la primera página del *feed*.
* **Infinite Scroll:** El `PostListViewModel` gestiona la lógica de paginación: detecta la aparición de un post cerca del final de la lista (umbral de 5 posts), llama al API con el `afterToken` del último post y añade los nuevos resultados.

---

## 🌟 Bonos y Buenas Prácticas Adicionales

* **Persistencia de la Primera Página (Core Data):** El `FetchPostsUseCase` implementa un *fallback* de caché: si la llamada a la API falla, intenta cargar los posts guardados en `CoreDataPostsRepository` (implementando el reto opcional de persistencia, aunque no fue uno de los dos seleccionados para el foco principal).
* **Design System Básico y Temas:**
    * Soporte completo para **Light/Dark Mode**.
    * Uso de *Asset Catalogs* para colores semánticos (`.appBackground`, etc.) y un archivo `DesignSystem.swift` para consistencia visual.
* **Manejo de Errores Avanzado:**
    * El *Use Case* maneja la lógica de *fallback* (API vs. Cache).
    * Se muestra una `ErrorView` con opción de **Reintento** que llama al `ViewModel` para recargar el contenido.
* **Accesibilidad Avanzada:** Uso adecuado de **Dynamic Type** y etiquetas/pistas de **VoiceOver** en todos los elementos interactivos y de contenido (incluyendo la traducción de etiquetas complejas al inglés).
* **Tests Unitarios:** Implementación de `PostListViewModelTests` para validar la lógica de carga, paginación y *fallback* de errores.

---

## ⚠️ Limitaciones Conocidas y Mejoras Futuras

* **Detalle con ViewModel:** `PostDetailView` recibe directamente el modelo `Post`. En una aplicación más grande, se debería inyectar un `PostDetailViewModel` con un `FetchPostDetailUseCase` para gestionar la carga de información adicional específica del detalle.
* **Desglose del Coordinador:** Para una escalabilidad aún mayor, el `AppCoordinator` podría delegar sus responsabilidades de navegación a un `PostsCoordinator` dedicado.
* **Errores en Core Data:** El manejo de errores en el CoreDataPostsRepository podría ser más robusto, incluyendo errores específicos durante el guardado o la recuperación.

* **Testing de UI/Snapshot:** Aunque hay tests unitarios para el ViewModel, se podrían añadir tests de UI (XCUITests) o Snapshot Tests para validar la apariencia y el comportamiento de la interfaz de usuario en diferentes configuraciones.
