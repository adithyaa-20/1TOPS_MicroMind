class c_1704174_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704174_6;
    c_1704174_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001z0x0z0z0x11z1010zzxxxxx01x0z1zxxzxxxzxzxzxzzzzxzxzxzzzxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
