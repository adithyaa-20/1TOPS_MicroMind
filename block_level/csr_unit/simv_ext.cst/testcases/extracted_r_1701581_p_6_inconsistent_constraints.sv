class c_1701581_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701581_6;
    c_1701581_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "010z0z10x10x1x01z01xxxz1xzzz0x0zzxxzxxxzzzzzxxzzzzzzxzzxxxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
