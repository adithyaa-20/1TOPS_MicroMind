class c_1700842_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700842_6;
    c_1700842_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz0xxzz0zz11xxx00zz100z1x000xz0xxzzxxzzxxxzzzzxzxzzzxzxzxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
