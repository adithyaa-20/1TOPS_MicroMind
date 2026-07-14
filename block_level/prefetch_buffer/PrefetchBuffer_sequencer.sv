//------------------------------------------------------------------------
// PrefetchBuffer_sequencer.sv
// Sequencers for Agent 1 (fetch) and Agent 2 (decode).
//------------------------------------------------------------------------
typedef uvm_sequencer #(PrefetchBuffer_fetch_seq_item)  PrefetchBuffer_fetch_sequencer;
typedef uvm_sequencer #(PrefetchBuffer_decode_seq_item) PrefetchBuffer_decode_sequencer;
