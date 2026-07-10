class c_1701322_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701322_6;
    c_1701322_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0110xx01xzx10x1zx1zx01x1xxx0x0x1zzxxzzxzzzxzzzzzxzxzxxxzxzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
