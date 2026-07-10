class c_1700195_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700195_6;
    c_1700195_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zx0x10x0110xx00zxx01z10x10110zzxzxxzzzzzzzxzzxxzxzzxxzxxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
