class c_272_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_272_5;
    c_272_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z1zxz10z01x01xz00xzx0z01x1011xzzzzzzzzzzzxxzzxzxzzxzxxzzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
