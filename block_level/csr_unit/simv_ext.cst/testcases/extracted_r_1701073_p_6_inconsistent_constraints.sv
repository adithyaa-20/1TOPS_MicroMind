class c_1701073_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701073_6;
    c_1701073_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z11zz100x0z001zzxz1xz1x011z1xxzzxzxzzzzzxxzxxxzxzzzxzxzxxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
