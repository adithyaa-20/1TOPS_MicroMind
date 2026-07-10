class c_1705007_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705007_6;
    c_1705007_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxzz10xx0x0x00xx001xxz1xx1x0zz00zxzzzxxxxxzzxxxxzxxxxxxzzzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
