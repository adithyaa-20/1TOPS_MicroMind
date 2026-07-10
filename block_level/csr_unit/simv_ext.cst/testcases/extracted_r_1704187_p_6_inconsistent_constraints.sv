class c_1704187_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704187_6;
    c_1704187_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz1zz0xxxxx00x0z0z1x0z1zx0zz10xzxxzxzzzxxxxxxxxzxxxzxzxzxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
