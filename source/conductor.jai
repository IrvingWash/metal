Conductor :: struct {
    track: Audio_Asset;
}

start_conductor :: (conductor: *Conductor) {
    Audio_Player.play_audio(*game.audio_player, conductor.track.audio_accessor);
    Audio_Player.set_volume_for_audio(*game.audio_player, conductor.track.audio_accessor, 0.1);
}

Event :: struct {
    entity_token:          Entity_Token;
    type:                  Type;
    spawn_timestamp:       float;
    launch_timestamp:      float;
    arrival_timestamp:     float;
    spawn_distance_factor: float;
    cell:                  [2]u8;
    flags:                 Event_Flags;
}

Event_Flags :: enum_flags {
    NONE;
    SPAWNED;
    LAUNCHED;
}

events := Event.[
    {
        spawn_timestamp       = 4.965,
        launch_timestamp      = 5.586,
        arrival_timestamp     = 5.793,
        spawn_distance_factor = 5,
        cell                  = [0,0],
    },
    {
        spawn_timestamp       = 4.965,
        launch_timestamp      = 5.586,
        arrival_timestamp   = 5.793,
        spawn_distance_factor = 5,
        cell                  = [0,1],
    },
    {
        spawn_timestamp       = 4.965,
        launch_timestamp      = 5.586,
        arrival_timestamp   = 5.793,
        spawn_distance_factor = 5,
        cell                  = [0,2],
    },
    {
        spawn_timestamp       = 4.965,
        launch_timestamp      = 5.586,
        arrival_timestamp   = 5.793,
        spawn_distance_factor = 5,
        cell                  = [1,0],
    },
    {
        spawn_timestamp       = 4.965,
        launch_timestamp      = 5.586,
        arrival_timestamp   = 5.793,
        spawn_distance_factor = 5,
        cell                  = [1,1],
    },
    {
        spawn_timestamp       = 4.965,
        launch_timestamp      = 5.586,
        arrival_timestamp   = 5.793,
        spawn_distance_factor = 5,
        cell                  = [1,2],
    },
    {
        spawn_timestamp       = 4.965,
        launch_timestamp      = 5.586,
        arrival_timestamp   = 5.793,
        spawn_distance_factor = 5,
        cell                  = [2,1],
    },
    {
        spawn_timestamp       = 4.965,
        launch_timestamp      = 5.586,
        arrival_timestamp   = 5.793,
        spawn_distance_factor = 5,
        cell                  = [2,2],
    },
];

update_conductor :: (conductor: *Conductor) {
    song_time := Audio_Player.get_current_position_in_seconds(game.audio_player, conductor.track.audio_accessor);

    for *event: events {
        if song_time >= event.spawn_timestamp && event.flags & .SPAWNED == 0 {
            entity := spawn_entity(*game.entity_manager, Enemy_Cube.{
                position = game.grid.cell_centers[event.cell[0]][event.cell[1]],
            });

            event.flags |= .SPAWNED;
            event.entity_token = entity.token;
        }

        if song_time >= event.launch_timestamp && event.flags & .LAUNCHED == 0 {
            entity := get_entity(*game.entity_manager, event.entity_token);
            entity.tint = { 1, 0, 0, 1 };
        }

        if event.flags & .SPAWNED {
            entity := get_entity(*game.entity_manager, event.entity_token);

            set_from_axis_and_angle(*entity.rotation, { 0, 0, 1 }, song_time * 50);

            target := game.grid.cell_centers[event.cell[0]][event.cell[1]];
            start  := game.camera.position + (target - game.camera.position) * event.spawn_distance_factor;

            progress := clamp(
                (song_time - event.launch_timestamp) / (event.arrival_timestamp - event.launch_timestamp),
                0,
                1,
            );
            entity.position = lerp(start, target, progress);
        }
    }
}



#scope_file

Audio_Player :: #import "Audio_Player";
