class c_1701874_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701874_6;
    c_1701874_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x10zxzzx111x1xx1z1001z0zzz111zxxzzzzzxzxzzzzzxxxzxxxzxzzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
