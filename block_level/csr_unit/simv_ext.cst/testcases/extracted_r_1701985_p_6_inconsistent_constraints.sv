class c_1701985_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701985_6;
    c_1701985_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xz011z10zz10z11x1x010z01z0011zzzzxzzxzzxzzzzxxxzxxxxxzxzzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
