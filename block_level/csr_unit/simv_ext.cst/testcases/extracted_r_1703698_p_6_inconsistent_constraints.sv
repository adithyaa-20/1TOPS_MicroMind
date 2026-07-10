class c_1703698_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703698_6;
    c_1703698_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11z111011x001z10110x0x0z10zz1x0zzzzxxzzxzxzzzzzxxzxxzxxxxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
