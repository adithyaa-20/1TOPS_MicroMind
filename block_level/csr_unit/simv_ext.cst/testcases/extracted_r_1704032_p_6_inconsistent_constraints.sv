class c_1704032_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704032_6;
    c_1704032_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx0xx010z0z0x0xzxzx0xzxxxxx11zxzxxxxzzxxxxxxzxzxzxxxzxxxxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
