class c_1704001_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704001_6;
    c_1704001_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zzx1x00011110xx001z1x0zzxx1z11xzxzzzxzzzzxzxzzzzxzxxxxxxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
