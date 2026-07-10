class c_1701489_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701489_6;
    c_1701489_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z110zz01zz0xx1xzzxz0zx0zx0z00x1zxzxzzzxzzxzxxzzzxzzzzxzxzxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
