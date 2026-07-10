class c_1703535_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703535_6;
    c_1703535_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z0zx000xx00x0zxz1x1xxzx111001zxxxxzzzzzxzzzxzzzxzxzzxzxzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
