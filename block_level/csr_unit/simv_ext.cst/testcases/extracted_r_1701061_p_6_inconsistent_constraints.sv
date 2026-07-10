class c_1701061_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701061_6;
    c_1701061_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0010z1zx111z101zxz1xzz110010z1x0xxzzzxzzzzzzxxzzxzzzxzzxxxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
