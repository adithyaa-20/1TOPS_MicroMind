class c_1700300_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700300_6;
    c_1700300_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0zxz0z1zz100100z1x11xx1zzzx101zzzxzzxzxxxzxzxxzzxzzxxzxzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
