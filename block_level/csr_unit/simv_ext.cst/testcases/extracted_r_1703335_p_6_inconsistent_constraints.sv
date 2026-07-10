class c_1703335_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703335_6;
    c_1703335_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzz1z101zxzzx0z0110zxx1zx11xx11zxzzxxzzxzxzzxxzxzxzzzxxzzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
