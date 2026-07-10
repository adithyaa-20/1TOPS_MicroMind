class c_1704546_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704546_6;
    c_1704546_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11001z1xz0001z01x01xx1zz00z1x1x1xxxzzzxzzxxxzxxzzzxxzzxxzzzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
