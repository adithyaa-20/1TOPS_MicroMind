class c_1702448_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702448_6;
    c_1702448_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzz0xzz0z11zxxz00xx110zzzz1z01zzxxzxzzzxxxzzxzzxzxzzzxxxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
