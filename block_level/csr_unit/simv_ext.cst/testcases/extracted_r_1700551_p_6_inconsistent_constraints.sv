class c_1700551_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700551_6;
    c_1700551_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111x0000x01z1x0010z1z01x11110001xzzzzzxzxxzzxxxzxxzzxzzzzxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
