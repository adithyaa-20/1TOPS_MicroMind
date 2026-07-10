class c_1702617_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702617_6;
    c_1702617_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0xx1x0zz11zzx1000x0xzz1zxx01x1xzxzzxxzxxzxxxxxxxxzzxxxzxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
