class c_1700425_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700425_6;
    c_1700425_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00zz00xx1x0010x1xx1xxz010x01x0xzzxzzzxzxzzxxxzzzxxzxxzxzzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
