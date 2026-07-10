class c_1701703_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701703_6;
    c_1701703_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11110111z10001x00xxzx111xx1x0z0xxxxxxzxxxzxxxzxzxxxxzxxzxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
