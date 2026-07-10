class c_1702816_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702816_6;
    c_1702816_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zx0x1xxxx1010x110zzxxz00x00z01zzzzzxxxzzxxzzzxxxxxzzxzzxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
