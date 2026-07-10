class c_1701266_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701266_6;
    c_1701266_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxxz0x01xxzz0xx11zz100z11zz01xx1zxzzxxxzxxxzzzxxxzxxxzxxxxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
