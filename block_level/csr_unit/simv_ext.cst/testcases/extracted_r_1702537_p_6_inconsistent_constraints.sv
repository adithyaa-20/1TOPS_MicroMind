class c_1702537_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702537_6;
    c_1702537_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01x0xx0zzx101x1101010z10zxxx1z0zxxzxxxxxzxzxzzzzzxxzxxzxxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
