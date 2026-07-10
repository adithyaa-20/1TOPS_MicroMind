class c_1704807_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704807_6;
    c_1704807_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1101100zzx0x11xz00001z111x1zzzxxzxzzzxxxxxxzzzxxzxzxxxxxxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
