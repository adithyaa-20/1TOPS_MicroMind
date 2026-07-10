class c_1704545_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704545_6;
    c_1704545_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xz0x11xz10xzxx0zz1x11z11110x00xzxzzxxzzxzxxxxzxxzzxzzxxzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
