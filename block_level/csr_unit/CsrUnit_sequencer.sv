// =============================================================================
// CsrUnit_sequencer.sv
// One sequencer per active agent (Section 2.2). Plain typedefs of the
// parameterised uvm_sequencer are sufficient since none of the three
// interfaces implement a handshake protocol.
// =============================================================================

typedef uvm_sequencer #(csr_decode_seq_item) csr_decode_sequencer;
typedef uvm_sequencer #(csr_trap_seq_item)   csr_trap_sequencer;
typedef uvm_sequencer #(csr_irq_seq_item)    csr_irq_sequencer;
