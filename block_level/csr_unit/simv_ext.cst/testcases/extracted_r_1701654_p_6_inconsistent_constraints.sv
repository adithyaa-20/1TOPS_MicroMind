class c_1701654_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701654_6;
    c_1701654_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0z0x0zxxz1x10z00x1011x11zzx001xzzxzxzzzxxzxzxxzxxzzxzxzzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
