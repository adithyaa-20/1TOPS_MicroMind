class c_1702664_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702664_6;
    c_1702664_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz01010z1zz1z11z1xzx1zx0xz10xx0zzzzzzxzxxxzzxzxxxzxxzxxzxxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
