class c_1703134_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703134_6;
    c_1703134_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "010z01zz1zx1z101zx100x0001zzxxzxxzzzzzzxxxzzzxxxzxzzxzzzxzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
