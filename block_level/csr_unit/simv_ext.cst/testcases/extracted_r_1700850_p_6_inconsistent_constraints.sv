class c_1700850_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700850_6;
    c_1700850_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01010x1110xxz1zx0zzz1z1001z1x1x0zxxxzxxzxxxzxxzzzxxxxxzzzzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
