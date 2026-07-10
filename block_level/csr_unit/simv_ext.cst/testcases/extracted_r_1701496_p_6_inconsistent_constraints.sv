class c_1701496_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701496_6;
    c_1701496_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011x10x00zxz1xx11zz00001xx1x1z0zzzxzxzxzzxxzzxzzxxxzzzxzzzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
