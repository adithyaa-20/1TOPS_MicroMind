class c_1703521_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703521_6;
    c_1703521_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10x1xz1110zxzz00x0zz11z11001x0zzzzzxzzzzzzzxzxzzzzxzxxxxzzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
