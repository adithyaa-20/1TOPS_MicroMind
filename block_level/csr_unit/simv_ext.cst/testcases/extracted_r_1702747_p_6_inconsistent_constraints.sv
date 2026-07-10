class c_1702747_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702747_6;
    c_1702747_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x01xzx1zx1z1x1xx11zxz0xz1zz0xzxzzzxxxxxzxxzzxxxzxzxxxxxxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
