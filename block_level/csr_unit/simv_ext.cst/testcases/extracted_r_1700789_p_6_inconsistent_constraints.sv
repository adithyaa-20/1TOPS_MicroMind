class c_1700789_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700789_6;
    c_1700789_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0x101x10zz001x0001zxzxzxz1xx1zzzzxxxzxzxzxzxzzzzxzzzxzzxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
