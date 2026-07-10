class c_1700986_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700986_6;
    c_1700986_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z10z11zz011011z0xz0x00z0zx011x1xzxxzxxxxzzzzxzzxzzzzzxzzxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
