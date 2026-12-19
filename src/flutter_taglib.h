#ifndef FLUTTER_TAGLIB_H
#define FLUTTER_TAGLIB_H

#include <stdint.h>

#if _WIN32
#define FFI_PLUGIN_EXPORT __declspec(dllexport)
#else
#define FFI_PLUGIN_EXPORT __attribute__((visibility("default")))
#endif

#ifdef __cplusplus
extern "C" {
#endif

// Opaque struct pointer for TagLib File bridge
typedef struct TagLibBridgeFile TagLibBridgeFile;

// Open a file by file path. Returns NULL if failed.
FFI_PLUGIN_EXPORT TagLibBridgeFile* taglib_bridge_open(const char* filepath);

// Open a file by file path with audio properties read style (0=Fast, 1=Average, 2=Accurate, 3=None).
FFI_PLUGIN_EXPORT TagLibBridgeFile* taglib_bridge_open_with_style(const char* filepath, int read_style);

// Open a file by file path with audio properties read style and explicit read-only mode.
// When read_only != 0, opens a read-only FileStream (allowing concurrent readers on Windows).
FFI_PLUGIN_EXPORT TagLibBridgeFile* taglib_bridge_open_with_options(const char* filepath, int read_style, int read_only);

// Open a file by File Descriptor (FD). Returns NULL if failed.
FFI_PLUGIN_EXPORT TagLibBridgeFile* taglib_bridge_open_fd(int fd);

// Open a file by File Descriptor (FD) with audio properties read style.
FFI_PLUGIN_EXPORT TagLibBridgeFile* taglib_bridge_open_fd_with_style(int fd, int read_style);

// Open a file by File Descriptor (FD) with audio properties read style and explicit read-only mode.
FFI_PLUGIN_EXPORT TagLibBridgeFile* taglib_bridge_open_fd_with_options(int fd, int read_style, int read_only);

// Open a remote file via HTTP/HTTPS URL with range-based stream.
// headers_json: optional JSON string containing key-value headers, e.g. "{\"Authorization\":\"Bearer xxx\"}" or NULL.
// read_style: 0=Fast, 1=Average, 2=Accurate, 3=None.
// timeout_ms: connection and read timeout in milliseconds (e.g. 15000). 0 for default.
FFI_PLUGIN_EXPORT TagLibBridgeFile* taglib_bridge_open_http(const char* url, const char* headers_json, int read_style, int timeout_ms);

// Whether any HTTP range read failed or came back short while parsing.
// Returns 1 if so, 0 when everything was read completely (or the file was opened from disk).
// TagLib silently drops a whole tag block it cannot read in full, so an empty tag +
// this flag means "retry", not "this file has no tags".
FFI_PLUGIN_EXPORT int taglib_bridge_had_read_error(TagLibBridgeFile* file);

// Save changes to the file. Returns 1 on success, 0 on failure.
FFI_PLUGIN_EXPORT int taglib_bridge_save(TagLibBridgeFile* file);

// Close and free resources.
FFI_PLUGIN_EXPORT void taglib_bridge_close(TagLibBridgeFile* file);

// Read string properties. The returned strings are managed by the bridge and must NOT be freed.
FFI_PLUGIN_EXPORT const char* taglib_bridge_get_title(TagLibBridgeFile* file);
FFI_PLUGIN_EXPORT const char* taglib_bridge_get_artist(TagLibBridgeFile* file);
FFI_PLUGIN_EXPORT const char* taglib_bridge_get_album(TagLibBridgeFile* file);
FFI_PLUGIN_EXPORT const char* taglib_bridge_get_genre(TagLibBridgeFile* file);
FFI_PLUGIN_EXPORT const char* taglib_bridge_get_comment(TagLibBridgeFile* file);

// Read integer properties
FFI_PLUGIN_EXPORT uint32_t taglib_bridge_get_year(TagLibBridgeFile* file);
FFI_PLUGIN_EXPORT uint32_t taglib_bridge_get_track(TagLibBridgeFile* file);
FFI_PLUGIN_EXPORT uint32_t taglib_bridge_get_rating(TagLibBridgeFile* file);

// Write string properties
FFI_PLUGIN_EXPORT void taglib_bridge_set_title(TagLibBridgeFile* file, const char* title);
FFI_PLUGIN_EXPORT void taglib_bridge_set_artist(TagLibBridgeFile* file, const char* artist);
FFI_PLUGIN_EXPORT void taglib_bridge_set_album(TagLibBridgeFile* file, const char* album);
FFI_PLUGIN_EXPORT void taglib_bridge_set_genre(TagLibBridgeFile* file, const char* genre);
FFI_PLUGIN_EXPORT void taglib_bridge_set_comment(TagLibBridgeFile* file, const char* comment);

// Write integer properties
FFI_PLUGIN_EXPORT void taglib_bridge_set_year(TagLibBridgeFile* file, uint32_t year);
FFI_PLUGIN_EXPORT void taglib_bridge_set_track(TagLibBridgeFile* file, uint32_t track);

// Read audio properties
FFI_PLUGIN_EXPORT int taglib_bridge_get_duration(TagLibBridgeFile* file); // milliseconds
FFI_PLUGIN_EXPORT int taglib_bridge_get_bitrate(TagLibBridgeFile* file);  // kbps
FFI_PLUGIN_EXPORT int taglib_bridge_get_samplerate(TagLibBridgeFile* file); // Hz
FFI_PLUGIN_EXPORT int taglib_bridge_get_channels(TagLibBridgeFile* file);
FFI_PLUGIN_EXPORT const char* taglib_bridge_get_bitrate_mode(TagLibBridgeFile* file);
FFI_PLUGIN_EXPORT const char* taglib_bridge_get_format(TagLibBridgeFile* file);
FFI_PLUGIN_EXPORT int taglib_bridge_get_bit_depth(TagLibBridgeFile* file);

// Whether the audio is losslessly encoded.
// Returns 1 for lossless, 0 for lossy, and -1 when it cannot be determined.
FFI_PLUGIN_EXPORT int taglib_bridge_is_lossless(TagLibBridgeFile* file);

// Album Art / Picture APIs
FFI_PLUGIN_EXPORT int taglib_bridge_has_cover(TagLibBridgeFile* file);
FFI_PLUGIN_EXPORT uint32_t taglib_bridge_get_cover_data_size(TagLibBridgeFile* file);
FFI_PLUGIN_EXPORT int taglib_bridge_get_cover_data(TagLibBridgeFile* file, uint8_t* buffer, uint32_t buffer_size);
FFI_PLUGIN_EXPORT const char* taglib_bridge_get_cover_mime_type(TagLibBridgeFile* file);

// Front cover bytes only, without materializing the other pictures or their
// metadata. Prefers the picture typed "Front Cover", falling back to the first.
// Call taglib_bridge_front_cover_size first: it resolves and caches the bytes
// and returns their size (0 when there is no cover). Then call
// taglib_bridge_front_cover_data to copy them out, which releases the cache.
FFI_PLUGIN_EXPORT uint32_t taglib_bridge_front_cover_size(TagLibBridgeFile* file);
FFI_PLUGIN_EXPORT int taglib_bridge_front_cover_data(TagLibBridgeFile* file, uint8_t* buffer, uint32_t buffer_size);

// Write album art. mime_type can be "image/jpeg" or "image/png". Pass data=NULL, size=0 to remove cover.
FFI_PLUGIN_EXPORT int taglib_bridge_set_cover(TagLibBridgeFile* file, const char* mime_type, const uint8_t* data, uint32_t size);

typedef struct TagLibBridgePictures TagLibBridgePictures;

FFI_PLUGIN_EXPORT TagLibBridgePictures* taglib_bridge_pictures_create();
FFI_PLUGIN_EXPORT void taglib_bridge_pictures_free(TagLibBridgePictures* pictures);
FFI_PLUGIN_EXPORT TagLibBridgePictures* taglib_bridge_pictures_get(TagLibBridgeFile* file);
FFI_PLUGIN_EXPORT int taglib_bridge_pictures_set(TagLibBridgeFile* file, TagLibBridgePictures* pictures);
FFI_PLUGIN_EXPORT int taglib_bridge_pictures_size(TagLibBridgePictures* pictures);
FFI_PLUGIN_EXPORT uint32_t taglib_bridge_pictures_data_size(TagLibBridgePictures* pictures, int index);
FFI_PLUGIN_EXPORT int taglib_bridge_pictures_data(TagLibBridgePictures* pictures, int index, uint8_t* buffer, uint32_t buffer_size);
FFI_PLUGIN_EXPORT const char* taglib_bridge_pictures_mime_type(TagLibBridgePictures* pictures, int index);
FFI_PLUGIN_EXPORT const char* taglib_bridge_pictures_description(TagLibBridgePictures* pictures, int index);
FFI_PLUGIN_EXPORT const char* taglib_bridge_pictures_picture_type(TagLibBridgePictures* pictures, int index);
FFI_PLUGIN_EXPORT void taglib_bridge_pictures_add(TagLibBridgePictures* pictures, const uint8_t* data, uint32_t size, const char* mime_type, const char* picture_type, const char* description);

// PropertyMap / Property Dictionary APIs
typedef struct TagLibBridgeProperties TagLibBridgeProperties;

FFI_PLUGIN_EXPORT TagLibBridgeProperties* taglib_bridge_properties_create();
FFI_PLUGIN_EXPORT void taglib_bridge_properties_free(TagLibBridgeProperties* props);
FFI_PLUGIN_EXPORT TagLibBridgeProperties* taglib_bridge_properties_get(TagLibBridgeFile* file);
FFI_PLUGIN_EXPORT TagLibBridgeProperties* taglib_bridge_properties_set(TagLibBridgeFile* file, TagLibBridgeProperties* props);
FFI_PLUGIN_EXPORT int taglib_bridge_properties_size(TagLibBridgeProperties* props);
FFI_PLUGIN_EXPORT const char* taglib_bridge_properties_key(TagLibBridgeProperties* props, int index);
FFI_PLUGIN_EXPORT int taglib_bridge_properties_value_count(TagLibBridgeProperties* props, const char* key);
FFI_PLUGIN_EXPORT const char* taglib_bridge_properties_value(TagLibBridgeProperties* props, const char* key, int value_index);
FFI_PLUGIN_EXPORT void taglib_bridge_properties_add(TagLibBridgeProperties* props, const char* key, const char* value);

#ifdef __cplusplus
}
#endif

#endif // FLUTTER_TAGLIB_H
