alter table public.clean_maps drop constraint clean_maps_print_check;
alter table public.clean_maps add constraint clean_maps_print_check check (char_length(print) <= 625000);
