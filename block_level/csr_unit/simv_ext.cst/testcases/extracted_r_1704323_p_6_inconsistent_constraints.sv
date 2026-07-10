class c_1704323_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704323_6;
    c_1704323_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xz0xz1000x10xxx11011010zzx0x00zzzzxxxxxxxzzzxzxxzxxzxxzzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
