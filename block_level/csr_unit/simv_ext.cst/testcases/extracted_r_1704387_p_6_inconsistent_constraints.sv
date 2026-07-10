class c_1704387_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704387_6;
    c_1704387_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10z10zz01010zxxz001z1x010xxx0x1zxzzxzzxxxzxxxzzzxxxxzxxzzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
