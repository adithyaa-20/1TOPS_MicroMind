class c_1701766_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701766_6;
    c_1701766_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zxxxzzxxzz000z00z0101xxzz1z0xxzxzxxxxxxzzxzxzzxzzxzxzzzzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
