class c_1701671_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701671_6;
    c_1701671_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z00x10z0xzx0x11z010z110x0z100x0xxzzxxzzxxxzzxxzxzzzzxxzzxzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
