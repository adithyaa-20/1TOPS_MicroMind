class c_1704681_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704681_6;
    c_1704681_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z00zz0x0zx1z1x1x00xx01z1x11z110zzxzzzxzzzzxxxxxxxzxxzzzxxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
