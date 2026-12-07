revoke update on public.blocks from authenticated;
drop trigger blocks_end_friendship on public.blocks;
create trigger blocks_end_friendship after insert or update of blocker, blocked on public.blocks
  for each row execute function public.end_friendship_on_block();
