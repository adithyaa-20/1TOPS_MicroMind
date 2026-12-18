`ifndef IRQTRANSACTION_INCLUDED_
`define IRQTRANSACTION_INCLUDED_

// One observed change on the interrupt lines (see IrqMonitor).
class IrqTransaction extends uvm_sequence_item;
  `uvm_object_utils(IrqTransaction)

  typedef enum {IRQ_RISE, IRQ_FALL, IRQ_ID_CHANGE, SRC_CHANGE} kind_e;

  kind_e     kind;
  bit        irq;        // plic_irq_o after the change
  bit [3:0]  irq_id;     // plic_irq_id_o after the change
  bit [9:0]  intr_src;   // source lines into the PLIC after the change
  time       t;          // simulation time of the change

  function new(string name = "IrqTransaction");
    super.new(name);
  endfunction : new

  function string convert2string();
    return $sformatf("%s irq=%0b id=%0d intr_src=0x%03h @%0t", kind.name(), irq, irq_id, intr_src, t);
  endfunction : convert2string

endclass : IrqTransaction

`endif
