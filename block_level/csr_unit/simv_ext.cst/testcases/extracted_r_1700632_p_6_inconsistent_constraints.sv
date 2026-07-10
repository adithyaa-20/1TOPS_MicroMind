class c_1700632_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700632_6;
    c_1700632_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx000x01x1zzx0xzx011xx11x11xz010zzxxxxzzxzxxzxzxzxxzzzxzzxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
