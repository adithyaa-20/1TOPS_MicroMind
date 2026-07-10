class c_1703071_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703071_6;
    c_1703071_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11100z11001z0zx11011xzx110011101zzxzzzxxzzzzzzzxxzxzzxzxxzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
