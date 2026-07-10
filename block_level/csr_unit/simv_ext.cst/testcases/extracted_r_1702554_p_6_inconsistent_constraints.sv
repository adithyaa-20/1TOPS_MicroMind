class c_1702554_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702554_6;
    c_1702554_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx00z0z100zzz10xz1x0x1011zz1xx1xxzzxzxxzzzzxxxxxzxxxzxxzzzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
