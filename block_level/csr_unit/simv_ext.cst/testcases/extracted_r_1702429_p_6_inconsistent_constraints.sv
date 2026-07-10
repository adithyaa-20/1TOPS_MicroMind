class c_1702429_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702429_6;
    c_1702429_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1x111z0010xzz00zxz0111z1zzzz1xxzxxzxxzxzzxzzxzxzxzxzxzxzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
