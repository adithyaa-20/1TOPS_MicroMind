class c_1702955_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702955_6;
    c_1702955_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1zzx0xxzxx01z011x0x1xx00xz10x1zxzzxzzzxxxxxzxxxxzzxxxzzxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
