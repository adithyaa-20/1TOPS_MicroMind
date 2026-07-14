class c_182_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_182_6;
    c_182_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xz0xzzx00x10z1x11z1xzzx0zx010zxzxzzzzxzxzxzxxzxxzzxxzzzzzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
