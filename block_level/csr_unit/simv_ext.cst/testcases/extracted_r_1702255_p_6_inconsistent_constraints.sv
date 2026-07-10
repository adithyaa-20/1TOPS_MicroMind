class c_1702255_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702255_6;
    c_1702255_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x111x10zzzzzx0xxzxx00xz01x0z01zxzzzxxzxzxzxxzzxzzzzxxxxzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
