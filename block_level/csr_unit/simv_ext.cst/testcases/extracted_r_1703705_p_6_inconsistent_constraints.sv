class c_1703705_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703705_6;
    c_1703705_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z11z11z1xzxx1z1x1xzx0z0zxzzxz1zzxzzxxxzzzxzxzzzxxxxzxzxxzzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
